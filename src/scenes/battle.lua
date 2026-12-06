-- 전투 화면: 왼쪽 필드(지휘관 + 병사), 오른쪽 슬롯.
-- 슬롯이 당첨되면 그 심볼의 병사가 소환되어 지휘관 뒤 대열에 합류한다.

local Field = require("src.world.field")
local Commander = require("src.entities.commander")
local Soldier = require("src.entities.soldier")
local Slot = require("src.ui.slot")

local Battle = {}

local AREA_W = 640        -- 필드 너비 (오른쪽 384px는 슬롯 영역)
local MAX_SOLDIERS = 30
local COLS = 5            -- 대열 한 줄에 서는 병사 수
local GAP = 30            -- 대열 간격(px)

local field, commander, slot
local soldiers = {}

-- i번째 병사가 설 자리: 지휘관 아래쪽에 5명씩 줄지어 선다
local function formationSpot(i)
  local cx, cy = commander:center()
  local col = (i - 1) % COLS
  local row = math.floor((i - 1) / COLS)
  return cx + (col - (COLS - 1) / 2) * GAP, cy + 45 + row * GAP
end

local function summon(symbol, x, y)
  if #soldiers >= MAX_SOLDIERS then return end
  table.insert(soldiers, Soldier.new(symbol, x, y))
end

function Battle.load()
  local h = love.graphics.getHeight()
  field = Field.new(AREA_W, h)
  commander = Commander.new(280, 200)
  -- 오른쪽 영역(384px) 가운데에 240px 슬롯
  slot = Slot.new(AREA_W + 72, 200, summon)
end

function Battle.update(dt)
  commander:update(dt, AREA_W, love.graphics.getHeight())
  slot:update(dt)
  for i, s in ipairs(soldiers) do
    s:setTarget(formationSpot(i))
    s:update(dt)
  end
end

function Battle.draw()
  field:draw()
  commander:draw()
  for _, s in ipairs(soldiers) do s:draw() end
  slot:draw()

  love.graphics.setColor(1, 1, 1)
  love.graphics.print("WASD / Arrows: move   SPACE: spin   ESC: quit", 10, 10)
  love.graphics.print(string.format("Soldiers: %d / %d", #soldiers, MAX_SOLDIERS), 10, 30)
end

function Battle.keypressed(key, scancode)
  if scancode == "space" then slot:spin() end
end

return Battle
