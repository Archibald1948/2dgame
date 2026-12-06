-- 전투 필드 바닥: 격자와 고정된 돌(움직임을 느끼게 해 주는 기준점)

local Field = {}
Field.__index = Field

local GRID = 40     -- 격자 한 칸 크기(px)
local ROCKS = 12    -- 돌 개수

function Field.new(w, h)
  local self = setmetatable({}, Field)
  self.w, self.h = w, h
  -- 돌 위치는 만들 때 한 번만 정한다(이후 고정)
  self.rocks = {}
  for i = 1, ROCKS do
    self.rocks[i] = { x = love.math.random(20, w - 20), y = love.math.random(20, h - 20) }
  end
  return self
end

function Field:draw()
  love.graphics.setColor(1, 1, 1, 0.07)
  for gx = 0, self.w, GRID do love.graphics.line(gx, 0, gx, self.h) end
  for gy = 0, self.h, GRID do love.graphics.line(0, gy, self.w, gy) end

  love.graphics.setColor(0.45, 0.5, 0.47)
  for _, r in ipairs(self.rocks) do love.graphics.circle("fill", r.x, r.y, 6) end
end

return Field
