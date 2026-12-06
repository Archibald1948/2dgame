-- 3x3 슬롯머신: 릴 3개가 위에서 아래로 돌다가 왼쪽부터 차례로 멈춘다.
-- 가로 3줄 + 세로 3줄 + 대각선 2줄 중 같은 심볼 3개가 이어지면 당첨(빙고처럼).
-- 당첨된 줄마다 onWin(심볼, 줄 가운데 x, y)을 불러 준다.

local SYMBOLS = require("src.data.symbols")
local Shapes = require("src.ui.shapes")
local Fonts = require("src.core.fonts")

local Slot = {}
Slot.__index = Slot

local CELL = 80           -- 칸 크기(px)
local STRIP_LEN = 24      -- 릴 하나에 들어가는 심볼 수
local SPIN_SPEED = 18     -- 도는 속도(칸/초)
local STOP_EASE = 0.45    -- 멈출 때 감속 시간(초)

-- 당첨 줄: 각 줄은 {열, 행} 3개 (행 0 = 맨 위)
local LINES = {
  { { 1, 0 }, { 2, 0 }, { 3, 0 } },
  { { 1, 1 }, { 2, 1 }, { 3, 1 } },
  { { 1, 2 }, { 2, 2 }, { 3, 2 } },
  { { 1, 0 }, { 1, 1 }, { 1, 2 } },
  { { 2, 0 }, { 2, 1 }, { 2, 2 } },
  { { 3, 0 }, { 3, 1 }, { 3, 2 } },
  { { 1, 0 }, { 2, 1 }, { 3, 2 } },
  { { 1, 2 }, { 2, 1 }, { 3, 0 } },
}

-- 살짝 지나쳤다가 제자리로 돌아오는 감속 곡선
local function backOut(t)
  local c1 = 1.70158
  local c3 = c1 + 1
  return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end

local function newReel()
  local strip = {}
  for i = 1, STRIP_LEN do strip[i] = love.math.random(#SYMBOLS) end
  return { strip = strip, offset = 0, state = "idle" }
end

-- onWin: 당첨 줄마다 불릴 함수 (없어도 됨)
function Slot.new(x, y, onWin)
  local self = setmetatable({}, Slot)
  self.x, self.y = x, y
  self.onWin = onWin
  self.reels = { newReel(), newReel(), newReel() }
  self.wins = {}          -- 당첨된 줄 번호 목록
  self.flash = 0          -- 당첨 반짝임 남은 시간
  return self
end

function Slot:isSpinning()
  for _, r in ipairs(self.reels) do
    if r.state ~= "idle" then return true end
  end
  return false
end

-- 화면에 안 보이는 부분의 심볼을 새로 섞는다.
-- 띠가 고정이면 같은 심볼이 연달아 있는 자리에서 세로줄이 계속 당첨되므로, 돌릴 때마다 섞는다.
local function reshuffle(r)
  local base = math.floor(r.offset)
  local visible = {}
  for k = -1, 3 do visible[(base - k) % STRIP_LEN + 1] = true end
  for i = 1, STRIP_LEN do
    if not visible[i] then r.strip[i] = love.math.random(#SYMBOLS) end
  end
end

function Slot:spin()
  if self:isSpinning() then return end
  self.wins = {}
  for i, r in ipairs(self.reels) do
    reshuffle(r)
    r.state = "spinning"
    r.timer = 0.35 + i * 0.25  -- 왼쪽 릴부터 차례로 멈추도록 시간 차
  end
end

-- 화면의 (열, 행)에 보이는 심볼 번호
function Slot:symbolAt(col, row)
  local r = self.reels[col]
  local base = math.floor(r.offset + 0.5)
  return r.strip[(base - row) % STRIP_LEN + 1]
end

-- (열, 행) 칸 가운데의 화면 좌표
function Slot:cellCenter(col, row)
  return self.x + (col - 0.5) * CELL, self.y + (row + 0.5) * CELL
end

function Slot:checkWins()
  for i, line in ipairs(LINES) do
    local a = self:symbolAt(line[1][1], line[1][2])
    local b = self:symbolAt(line[2][1], line[2][2])
    local c = self:symbolAt(line[3][1], line[3][2])
    if a == b and b == c then
      table.insert(self.wins, i)
      if self.onWin then
        self.onWin(SYMBOLS[a], self:cellCenter(line[2][1], line[2][2]))
      end
    end
  end
  if #self.wins > 0 then self.flash = 2.0 end
end

function Slot:update(dt)
  local justStopped = false
  for _, r in ipairs(self.reels) do
    if r.state == "spinning" then
      r.offset = r.offset + SPIN_SPEED * dt
      r.timer = r.timer - dt
      if r.timer <= 0 then
        -- 정수 칸에 맞춰 멈추도록 목표 위치를 정하고 감속 시작
        r.state = "stopping"
        r.from = r.offset
        r.to = math.ceil(r.offset) + 2
        r.t = 0
      end
    elseif r.state == "stopping" then
      r.t = r.t + dt / STOP_EASE
      if r.t >= 1 then
        r.offset = r.to % STRIP_LEN
        r.state = "idle"
        justStopped = true
      else
        r.offset = r.from + (r.to - r.from) * backOut(r.t)
      end
    end
  end
  if justStopped and not self:isSpinning() then self:checkWins() end
  if self.flash > 0 then self.flash = self.flash - dt end
end

function Slot:draw()
  local w, h = CELL * 3, CELL * 3

  -- 틀
  love.graphics.setColor(0.06, 0.07, 0.08)
  love.graphics.rectangle("fill", self.x - 10, self.y - 10, w + 20, h + 20, 10)
  love.graphics.setColor(0.13, 0.15, 0.17)
  love.graphics.rectangle("fill", self.x, self.y, w, h)

  -- 릴: 틀 밖으로 삐져나온 심볼은 잘라낸다(scissor)
  love.graphics.setScissor(self.x, self.y, w, h)
  for col, r in ipairs(self.reels) do
    local base = math.floor(r.offset)
    local frac = r.offset - base
    for k = -1, 3 do
      local s = SYMBOLS[r.strip[(base - k) % STRIP_LEN + 1]]
      local cx = self.x + (col - 0.5) * CELL
      local cy = self.y + (k + frac + 0.5) * CELL
      love.graphics.setColor(s.color)
      Shapes.draw(s.shape, cx, cy, CELL * 0.3)
    end
  end
  love.graphics.setScissor()

  -- 칸 구분선
  love.graphics.setColor(1, 1, 1, 0.08)
  for i = 1, 2 do
    love.graphics.line(self.x + i * CELL, self.y, self.x + i * CELL, self.y + h)
  end

  -- 당첨 줄 표시(깜빡임)
  if self.flash > 0 and math.floor(self.flash * 6) % 2 == 0 then
    love.graphics.setColor(1, 0.95, 0.5)
    love.graphics.setLineWidth(5)
    for _, i in ipairs(self.wins) do
      local line = LINES[i]
      local x1, y1 = self:cellCenter(line[1][1], line[1][2])
      local x3, y3 = self:cellCenter(line[3][1], line[3][2])
      love.graphics.line(x1, y1, x3, y3)
    end
    love.graphics.setLineWidth(1)
  end

  -- 안내 문구 (슬롯 아래 가운데)
  -- label: 바깥(전투 화면)에서 정해 주는 안내 문구. 예: "SPACE로 돌리기 (-10G)"
  local msg = self.label or "SPACE로 돌리기"
  love.graphics.setColor(1, 1, 1, 0.85)
  if self:isSpinning() then
    msg = "돌리는 중..."
  elseif #self.wins > 0 then
    msg = #self.wins .. "줄 당첨!"
    love.graphics.setColor(1, 0.95, 0.5)
  end
  local font = Fonts.get(12)
  love.graphics.setFont(font)
  love.graphics.print(msg, self.x + (w - font:getWidth(msg)) / 2, self.y + h + 16)
end

return Slot
