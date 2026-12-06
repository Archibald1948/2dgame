-- 전투 화면: 왼쪽 필드(지휘관, 병사, 적, 성벽), 오른쪽 슬롯.
--
-- 흐름: 골드로 슬롯을 돌림 → 당첨 줄마다 병사 소환 → 병사가 몰려오는 적과 싸움
--       → 적 처치/웨이브 클리어로 골드 획득 → 다시 슬롯. 성벽 목숨이 0이 되면 패배.

local B = require("src.data.balance")
local SYMBOLS = require("src.data.symbols")
local Field = require("src.world.field")
local Base = require("src.world.base")
local Commander = require("src.entities.commander")
local Soldier = require("src.entities.soldier")
local Enemy = require("src.entities.enemy")
local Projectile = require("src.entities.projectile")
local Slot = require("src.ui.slot")
local Hud = require("src.ui.hud")
local Panel = require("src.ui.panel")
local Effects = require("src.systems.effects")
local Waves = require("src.systems.waves")

local Battle = {}

local AREA_W = 640        -- 필드 너비 (오른쪽 384px는 슬롯 영역)
local COLS = 5            -- 대열 한 줄에 서는 병사 수
local GAP = 30            -- 대열 간격(px)
local GOLD_COLOR = { 0.98, 0.80, 0.25 }

local field, base, commander, slot, waves, fx
local soldiers, enemies, projectiles
local gold, gameState
local banner, bannerTimer

-- i번째 병사가 설 자리: 지휘관 아래쪽에 5명씩 줄지어 선다
local function formationSpot(i)
  local cx, cy = commander:center()
  local col = (i - 1) % COLS
  local row = math.floor((i - 1) / COLS)
  return cx + (col - (COLS - 1) / 2) * GAP, cy + 45 + row * GAP
end

local function symbolById(id)
  for _, s in ipairs(SYMBOLS) do
    if s.id == id then return s end
  end
end

local function showBanner(text)
  banner, bannerTimer = text, 2.0
end

-- 슬롯 당첨 줄마다 불린다
local function summon(symbol, x, y)
  if #soldiers >= B.maxSoldiers then
    fx:text(x, y, "병사 가득")
    return
  end
  table.insert(soldiers, Soldier.new(symbol, x, y))
end

-- 병사가 원거리 공격할 때 불린다
local function fire(soldier, target)
  local s = soldier.stats
  table.insert(projectiles, Projectile.new(soldier.x, soldier.y, target, s.atk, s.projectile, s.splash))
end

-- 죽은 것(dead)을 목록에서 빼면서, 빠질 때마다 onRemove 호출
local function sweep(list, onRemove)
  for i = #list, 1, -1 do
    if list[i].dead then
      if onRemove then onRemove(list[i]) end
      table.remove(list, i)
    end
  end
end

function Battle.load()
  local h = love.graphics.getHeight()
  soldiers, enemies, projectiles = {}, {}, {}
  gold = B.startGold
  gameState = "playing"         -- "playing" | "over" | "victory"
  banner, bannerTimer = nil, 0

  fx = Effects.new()
  field = Field.new(AREA_W, h)
  base = Base.new(AREA_W, h, B.lives)
  commander = Commander.new(AREA_W / 2 - 20, h * 0.55)
  slot = Slot.new(AREA_W + 72, 204, summon)

  waves = Waves.new({
    spawn = function(kind)
      local hpMul = 1 + B.enemyHpGrowth * (waves.wave - 1)
      table.insert(enemies, Enemy.new(kind, love.math.random(30, AREA_W - 30), -20, hpMul))
    end,
    alive = function() return #enemies end,
    clear = function(n)
      local bonus = B.waveBonusBase + B.waveBonusPerWave * n
      gold = gold + bonus
      showBanner(string.format("웨이브 %d 클리어!  +%dG", n, bonus))
    end,
  })

  -- 시작 병사
  local cx, cy = commander:center()
  for _, id in ipairs(B.startingUnits) do
    summon(symbolById(id), cx, cy)
  end
end

function Battle.update(dt)
  fx:update(dt)
  if bannerTimer > 0 then
    bannerTimer = bannerTimer - dt
    if bannerTimer <= 0 then banner = nil end
  end
  if gameState ~= "playing" then return end

  commander:update(dt, AREA_W, base.y)
  slot:update(dt)
  slot.label = (gold >= B.spinCost) and string.format("SPACE로 돌리기 (-%dG)", B.spinCost)
    or string.format("골드가 부족해요 (%dG 필요)", B.spinCost)
  waves:update(dt)
  base:update(dt)

  local ctx = { enemies = enemies, fx = fx, fire = fire }
  for i, s in ipairs(soldiers) do
    s:setSpot(formationSpot(i))
    s:update(dt, ctx)
  end
  for _, e in ipairs(enemies) do
    e:update(dt, soldiers, fx)
    -- 성벽에 닿으면 목숨 감소 (보상 없음)
    if not e.dead and e.y + e.radius >= base.y then
      base:hit(e.def.damage)
      fx:text(e.x, base.y - 10, "-" .. e.def.damage, { 1, 0.3, 0.3 })
      e.dead, e.reachedBase = true, true
    end
  end
  for _, p in ipairs(projectiles) do p:update(dt, enemies, fx) end

  -- 죽은 것 정리
  sweep(soldiers, function(s) fx:puff(s.x, s.y, s.symbol.color, 14) end)
  sweep(enemies, function(e)
    if not e.reachedBase then
      gold = gold + e.def.reward
      fx:text(e.x, e.y - 18, "+" .. e.def.reward .. "G", GOLD_COLOR)
      fx:puff(e.x, e.y, e.def.color, e.radius)
    end
  end)
  sweep(projectiles)

  if base.lives <= 0 then
    gameState = "over"
  elseif waves.state == "done" then
    gameState = "victory"
  end
end

function Battle.draw()
  local h = love.graphics.getHeight()
  local panelW = love.graphics.getWidth() - AREA_W
  Panel.drawBackground(AREA_W, panelW, h)   -- 병사보다 먼저: 슬롯에서 튀어나온 병사가 가려지지 않게
  field:draw()
  base:draw()
  commander:draw()

  -- 병사와 적은 y가 작은(위쪽) 것부터 그려야 아래쪽 것이 앞에 보인다
  local units = {}
  for _, s in ipairs(soldiers) do table.insert(units, s) end
  for _, e in ipairs(enemies) do table.insert(units, e) end
  table.sort(units, function(a, b) return a.y < b.y end)
  for _, u in ipairs(units) do u:draw() end

  for _, p in ipairs(projectiles) do p:draw() end
  fx:draw()
  Panel.drawContent(AREA_W, panelW, B.spinCost)
  slot:draw()

  Hud.draw({
    gold = gold, lives = base.lives, maxLives = base.maxLives,
    wave = waves.wave, maxWaves = B.maxWaves, waveState = waves.state, timer = waves.timer,
    soldiers = #soldiers, maxSoldiers = B.maxSoldiers,
    gameState = gameState, banner = banner,
    areaW = AREA_W, areaH = h,
  })
end

function Battle.keypressed(key, scancode)
  if gameState ~= "playing" then
    if scancode == "r" then Battle.load() end
    return
  end
  if scancode == "space" and not slot:isSpinning() and gold >= B.spinCost then
    gold = gold - B.spinCost
    slot:spin()
  end
end

return Battle
