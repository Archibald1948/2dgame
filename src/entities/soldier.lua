-- 병사: 슬롯 당첨 자리에서 태어나 지휘관 뒤 대열 자리로 날아가 따라다닌다.

local Shapes = require("src.ui.shapes")

local Soldier = {}
Soldier.__index = Soldier

local RADIUS = 11        -- 몸 크기
local FOLLOW = 6         -- 따라가는 민첩함(클수록 빨리 붙음)
local POP_TIME = 0.35    -- 등장 애니메이션 시간(초)

-- symbol: src/data/symbols.lua 의 항목 하나, (x, y): 태어나는 위치
function Soldier.new(symbol, x, y)
  local self = setmetatable({}, Soldier)
  self.symbol = symbol
  self.x, self.y = x, y
  self.tx, self.ty = x, y      -- 가려는 목표 위치
  self.age = 0
  return self
end

function Soldier:setTarget(tx, ty)
  self.tx, self.ty = tx, ty
end

function Soldier:update(dt)
  self.age = self.age + dt
  -- 목표와의 거리의 일정 비율만큼 다가간다: 멀면 빠르게, 가까우면 천천히(부드러운 감속)
  local k = math.min(1, FOLLOW * dt)
  self.x = self.x + (self.tx - self.x) * k
  self.y = self.y + (self.ty - self.y) * k
end

function Soldier:draw()
  -- 등장할 때 0에서 커지면서 살짝 튀어 오르는 크기 변화
  local t = math.min(1, self.age / POP_TIME)
  local scale = t + 0.4 * math.sin(t * math.pi)
  local r = RADIUS * scale

  -- 그림자
  love.graphics.setColor(0, 0, 0, 0.3)
  love.graphics.ellipse("fill", self.x, self.y + RADIUS, r * 0.9, r * 0.35)

  -- 몸: 짙은 원 위에 심볼 모양
  love.graphics.setColor(0.08, 0.09, 0.10)
  love.graphics.circle("fill", self.x, self.y, r + 3)
  love.graphics.setColor(self.symbol.color)
  Shapes.draw(self.symbol.shape, self.x, self.y, r * 0.85)
end

return Soldier
