-- 지휘관: WASD/화살표로 움직이는 노란 상자. 병사들이 이 뒤를 따라온다.

local Input = require("src.core.input")

local Commander = {}
Commander.__index = Commander

local SIZE = 40
local SPEED = 250        -- 초당 px
local TRAIL_LEN = 25     -- 잔상 길이(프레임 수)

function Commander.new(x, y)
  local self = setmetatable({}, Commander)
  self.x, self.y = x, y        -- 왼쪽 위 모서리
  self.size = SIZE
  self.trail = {}
  return self
end

-- 상자 중심 좌표
function Commander:center()
  return self.x + SIZE / 2, self.y + SIZE / 2
end

-- bw, bh: 움직일 수 있는 영역 크기
function Commander:update(dt, bw, bh)
  if Input.down("up")    then self.y = self.y - SPEED * dt end
  if Input.down("down")  then self.y = self.y + SPEED * dt end
  if Input.down("left")  then self.x = self.x - SPEED * dt end
  if Input.down("right") then self.x = self.x + SPEED * dt end

  -- 영역 밖으로 나가지 않게 막기(clamp)
  self.x = math.max(0, math.min(bw - SIZE, self.x))
  self.y = math.max(0, math.min(bh - SIZE, self.y))

  -- 잔상: 현재 위치를 맨 앞에 넣고 오래된 것은 버린다
  table.insert(self.trail, 1, { x = self.x, y = self.y })
  if #self.trail > TRAIL_LEN then table.remove(self.trail) end
end

function Commander:draw()
  -- 잔상: 오래될수록 흐리고 작게
  for i = #self.trail, 1, -1 do
    local t = self.trail[i]
    local k = 1 - i / TRAIL_LEN
    local s = SIZE * (0.4 + 0.6 * k)
    local off = (SIZE - s) / 2
    love.graphics.setColor(1, 0.8, 0.2, 0.25 * k)
    love.graphics.rectangle("fill", t.x + off, t.y + off, s, s)
  end

  love.graphics.setColor(1, 0.8, 0.2)
  love.graphics.rectangle("fill", self.x, self.y, SIZE, SIZE)
end

return Commander
