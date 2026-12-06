-- 성벽: 필드 맨 아래. 적이 여기에 닿으면 목숨이 줄어든다.

local Base = {}
Base.__index = Base

local HEIGHT = 24
local BRICK = 32

function Base.new(w, h, lives)
  local self = setmetatable({}, Base)
  self.w = w
  self.y = h - HEIGHT        -- 성벽 윗면 y. 적이 이 선을 넘으면 도착
  self.lives, self.maxLives = lives, lives
  self.flash = 0
  return self
end

function Base:hit(n)
  self.lives = math.max(0, self.lives - n)
  self.flash = 0.3
end

function Base:update(dt)
  self.flash = math.max(0, self.flash - dt)
end

function Base:draw()
  -- 벽돌 벽
  love.graphics.setColor(0.30, 0.27, 0.24)
  love.graphics.rectangle("fill", 0, self.y, self.w, HEIGHT)
  love.graphics.setColor(0.18, 0.16, 0.14)
  love.graphics.line(0, self.y + HEIGHT / 2, self.w, self.y + HEIGHT / 2)
  for x = 0, self.w, BRICK do
    love.graphics.line(x, self.y, x, self.y + HEIGHT / 2)
    love.graphics.line(x + BRICK / 2, self.y + HEIGHT / 2, x + BRICK / 2, self.y + HEIGHT)
  end
  love.graphics.setColor(0.45, 0.41, 0.36)
  love.graphics.rectangle("fill", 0, self.y, self.w, 3)

  -- 맞으면 붉게 번쩍
  if self.flash > 0 then
    love.graphics.setColor(1, 0.2, 0.2, self.flash * 1.5)
    love.graphics.rectangle("fill", 0, self.y, self.w, HEIGHT)
  end
end

return Base
