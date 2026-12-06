-- 적: 위에서 아래(성벽)로 내려오다가 병사와 부딪히면 멈춰서 싸운다.

local ENEMIES = require("src.data.enemies")
local Combat = require("src.systems.combat")

local Enemy = {}
Enemy.__index = Enemy

local CONTACT = 20          -- 두 몸의 가장자리가 이 거리 안이면 "붙었다": 멈춰서 공격
local AGGRO = 80            -- 가장자리 기준 이 거리 안의 병사에게는 다가간다
local HIT_COLOR = { 1, 0.45, 0.45 }   -- 병사가 받은 데미지 숫자 색

-- kind: enemies.lua 의 키, hpMul: 웨이브별 체력 배율
function Enemy.new(kind, x, y, hpMul)
  local def = ENEMIES[kind]
  local self = setmetatable({}, Enemy)
  self.kind, self.def = kind, def
  self.x, self.y = x, y
  self.radius = def.radius
  self.maxHp = math.floor(def.hp * (hpMul or 1))
  self.hp = self.maxHp
  self.cd = 0
  self.flash = 0
  self.age = 0
  self.seed = love.math.random() * 10   -- 좌우 흔들림을 적마다 다르게
  return self
end

function Enemy:hit(dmg)
  self.hp = self.hp - dmg
  self.flash = 0.12
  if self.hp <= 0 then self.dead = true end
end

function Enemy:update(dt, soldiers, fx)
  self.age = self.age + dt
  self.cd = math.max(0, self.cd - dt)
  self.flash = math.max(0, self.flash - dt)

  local target, d = Combat.nearest(soldiers, self.x, self.y, self.radius + 11 + AGGRO)
  local gap = target and (d - self.radius - target.radius)   -- 가장자리 사이 거리
  if target and gap <= CONTACT then
    -- 병사와 붙었으면 멈춰서 공격
    if self.cd <= 0 then
      self.cd = self.def.cooldown
      Combat.damage(target, self.def.atk, fx, HIT_COLOR)
    end
  elseif target then
    -- 근처 병사에게 다가간다 (옆으로 흘러 지나가지 않도록)
    local step = math.min(self.def.speed * dt, gap - CONTACT)
    self.x = self.x + (target.x - self.x) / d * step
    self.y = self.y + (target.y - self.y) / d * step
  else
    -- 아래로 전진하면서 좌우로 살짝 흔들린다
    self.y = self.y + self.def.speed * dt
    self.x = self.x + math.sin(self.age * 3 + self.seed) * 10 * dt
  end
end

function Enemy:draw()
  local r = self.radius
  local squish = 1 + 0.06 * math.sin(self.age * 8 + self.seed)   -- 꿈틀거림

  -- 그림자
  love.graphics.setColor(0, 0, 0, 0.3)
  love.graphics.ellipse("fill", self.x, self.y + r * 0.9, r, r * 0.35)

  -- 몸 (맞으면 하얗게 번쩍)
  love.graphics.setColor(0.08, 0.06, 0.08)
  love.graphics.ellipse("fill", self.x, self.y, r + 2, (r + 2) * squish)
  if self.flash > 0 then
    love.graphics.setColor(1, 1, 1)
  else
    love.graphics.setColor(self.def.color)
  end
  love.graphics.ellipse("fill", self.x, self.y, r, r * squish)

  -- 눈 (아래쪽 성벽을 바라본다)
  local ex, ey, er = r * 0.35, r * 0.15, math.max(2, r * 0.22)
  love.graphics.setColor(1, 1, 1)
  love.graphics.circle("fill", self.x - ex, self.y + ey, er)
  love.graphics.circle("fill", self.x + ex, self.y + ey, er)
  love.graphics.setColor(0.1, 0.05, 0.1)
  love.graphics.circle("fill", self.x - ex, self.y + ey + er * 0.35, er * 0.5)
  love.graphics.circle("fill", self.x + ex, self.y + ey + er * 0.35, er * 0.5)

  -- 체력바 (닳았을 때만)
  if self.hp < self.maxHp then
    local w = r * 2
    local bx, by = self.x - r, self.y - r - 8
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", bx, by, w, 4)
    love.graphics.setColor(0.95, 0.3, 0.3)
    love.graphics.rectangle("fill", bx, by, w * math.max(0, self.hp / self.maxHp), 4)
  end
end

return Enemy
