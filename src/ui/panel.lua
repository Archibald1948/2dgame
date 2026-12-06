-- 오른쪽 안내 패널: 게임 방법, 병사 종류(심볼 → 병사), 조작키.
-- 슬롯은 이 패널 가운데에 따로 그려진다(slot.lua).
--
--   y  20  게임 방법 (제목 + 설명)
--   y 194  [슬롯 자리: 틀 194~454, 안내 문구 460]
--   y 484  병사 종류
--   y 576  조작

local SYMBOLS = require("src.data.symbols")
local Shapes = require("src.ui.shapes")
local Fonts = require("src.core.fonts")

local Panel = {}

local PAD = 24
local LINE = 18             -- 12px 글꼴 줄 간격

local GUIDE = {
  "슬롯을 돌려 병사를 모으고, 위에서 몰려오는",
  "적을 막아 아래쪽 성벽을 지키세요.",
  "",
  "· 같은 그림 3개가 가로, 세로, 대각선으로",
  "  이어지면 그 병사가 나와요",
  "· 적을 잡으면 골드, 웨이브를 막으면 보너스",
  "· 적이 성벽에 닿으면 목숨이 줄어요",
  "· 10웨이브를 버티면 승리!",
}

local DIM = { 1, 1, 1, 0.55 }
local TEXT = { 1, 1, 1, 0.85 }
local HEAD = { 0.98, 0.85, 0.45 }

-- 패널 배경: 필드 위 물체보다 먼저 그려서, 슬롯에서 튀어나온 병사가 가려지지 않게 한다
function Panel.drawBackground(x, w, h)
  love.graphics.setColor(0.07, 0.085, 0.085)
  love.graphics.rectangle("fill", x, 0, w, h)
  love.graphics.setColor(1, 1, 1, 0.06)
  love.graphics.line(x + 0.5, 0, x + 0.5, h)
end

-- spinCost: 조작 안내에 보여 줄 스핀 비용
function Panel.drawContent(x, w, spinCost)
  local left = x + PAD

  -- 게임 방법
  love.graphics.setFont(Fonts.get(24, "bold"))
  love.graphics.setColor(HEAD)
  love.graphics.print("게임 방법", left, 20)
  love.graphics.setFont(Fonts.get(12))
  love.graphics.setColor(TEXT)
  for i, line in ipairs(GUIDE) do
    love.graphics.print(line, left, 52 + (i - 1) * LINE)
  end

  -- 병사 종류: 2열로 아이콘 + 이름 + 역할
  love.graphics.setColor(DIM)
  love.graphics.print("병사 종류", left, 484)
  local colW = (w - PAD * 2) / 2
  for i, s in ipairs(SYMBOLS) do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local ix = left + col * colW
    local iy = 504 + row * 22
    love.graphics.setColor(s.color)
    Shapes.draw(s.shape, ix + 7, iy + 7, 7)
    love.graphics.setColor(TEXT)
    love.graphics.print(s.name, ix + 22, iy)
    love.graphics.setColor(DIM)
    love.graphics.print(s.role, ix + 22 + Fonts.get(12):getWidth(s.name) + 6, iy)
  end

  -- 조작
  local keys = {
    { "WASD / 방향키", "지휘관 이동 (병사가 따라와요)" },
    { "SPACE", string.format("슬롯 돌리기 (%dG)", spinCost) },
    { "ESC", "종료" },
  }
  for i, k in ipairs(keys) do
    local y = 576 + (i - 1) * LINE
    love.graphics.setColor(HEAD)
    love.graphics.print(k[1], left, y)
    love.graphics.setColor(TEXT)
    love.graphics.print(k[2], left + 110, y)
  end
end

return Panel
