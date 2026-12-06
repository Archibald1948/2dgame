-- 병사: 평소에는 지휘관 뒤 대열 자리를 따라다니고,
-- 근처에 적이 오면 달려가서(원거리는 사거리까지만) 공격한다.

local Shapes = require("src.ui.shapes")
local UNITS = require("src.data.units")
local Combat = require("src.systems.combat")

local Soldier = {}
Soldier.__index = Soldier

local RADIUS = 11        -- 몸 크기
local FOLLOW = 6         -- 대열로 돌아가는 민첩함(클수록 빨리 붙음)
local POP_TIME = 0.35    -- 등장 애니메이션 시간(초)
local AGGRO = 110        -- 사거리 + 이만큼 안에 적이 오면 싸우러 감
local LEASH = 240        -- 대열 자리에서 이보다 먼 적은 쫓지 않음

-- symbol: src/data/symbols.lua 의 항목 하나, (x, y): 태어나는 위치
function Soldier.new(symbol, x, y)
  local self = setmetatable({}, Soldier)
  self.symbol = symbol
  self.stats = UNITS[symbol.unit]
  self.maxHp = self.stats.hp
  self.hp = self.maxHp
  self.radius = RADIUS
  self.x, self.y = x, y
  self.tx, self.ty = x, y      -- 대열 자리
  self.age = 0
  self.cd = 0                  -- 다음 공격까지 남은 시간
  self.flash = 0
  return self
end

function Soldier:setSpot(tx, ty)
  self.tx, self.ty = tx, ty
end

function Soldier:hit(dmg)
  self.hp = self.hp - dmg
  self.flash = 0.12
  if self.hp <= 0 then self.dead = true end
end

-- 쫓아갈 적 고르기: 지금 대상이 살아 있고 너무 멀지 않으면 유지, 아니면 새로 찾기
function Soldier:pickTarget(enemies)
  local s = self.stats
  local t = self.target
  if t and (t.dead or Combat.dist(self.tx, self.ty, t.x, t.y) > LEASH) then t = nil end
  if not t then
    t = Combat.nearest(enemies, self.x, self.y, s.range + AGGRO + RADIUS + 12)
    if t and Combat.dist(self.tx, self.ty, t.x, t.y) > LEASH then t = nil end
  end
  self.target = t
  return t
end

-- ctx.enemies: 적 목록, ctx.fx: 효과, ctx.fire(soldier, target): 투사체 발사
function Soldier:update(dt, ctx)
  self.age = self.age + dt
  self.cd = math.max(0, self.cd - dt)
  self.flash = math.max(0, self.flash - dt)

  local s = self.stats
  local t = self:pickTarget(ctx.enemies)

  if t then
    local d = Combat.dist(self.x, self.y, t.x, t.y)
    local reach = s.range + t.radius + RADIUS   -- 가장자리 사이 거리 = range
    if d > reach then
      -- 사거리 안으로 다가간다
      local step = math.min(s.speed * dt, d - reach)
      self.x = self.x + (t.x - self.x) / d * step
      self.y = self.y + (t.y - self.y) / d * step
    elseif self.cd <= 0 then
      self.cd = s.cooldown
      if s.projectile then
        ctx.fire(self, t)
      else
        Combat.damage(t, s.atk, ctx.fx)
      end
    end
  else
    -- 싸울 적이 없으면 대열 자리로: 남은 거리의 일정 비율씩 다가가 부드럽게 멈춘다
    local k = math.min(1, FOLLOW * dt)
    self.x = self.x + (self.tx - self.x) * k
    self.y = self.y + (self.ty - self.y) * k
  end
end

function Soldier:draw()
  -- 등장할 때 0에서 커지면서 살짝 튀어 오르는 크기 변화
  local t = math.min(1, self.age / POP_TIME)
  local r = RADIUS * (t + 0.4 * math.sin(t * math.pi))

  -- 그림자
  love.graphics.setColor(0, 0, 0, 0.3)
  love.graphics.ellipse("fill", self.x, self.y + RADIUS, r * 0.9, r * 0.35)

  -- 몸: 짙은 원 위에 심볼 모양 (맞으면 하얗게 번쩍)
  love.graphics.setColor(0.08, 0.09, 0.10)
  love.graphics.circle("fill", self.x, self.y, r + 3)
  if self.flash > 0 then
    love.graphics.setColor(1, 1, 1)
  else
    love.graphics.setColor(self.symbol.color)
  end
  Shapes.draw(self.symbol.shape, self.x, self.y, r * 0.85)

  -- 체력바 (닳았을 때만)
  if self.hp < self.maxHp then
    local w = RADIUS * 2
    local bx, by = self.x - RADIUS, self.y - RADIUS - 9
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", bx, by, w, 3)
    love.graphics.setColor(0.4, 0.9, 0.5)
    love.graphics.rectangle("fill", bx, by, w * math.max(0, self.hp / self.maxHp), 3)
  end
end

return Soldier
