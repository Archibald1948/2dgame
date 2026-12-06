-- 화면 정보 표시: 골드, 목숨, 웨이브, 병사 수, 그리고 큰 안내 문구
-- 글꼴은 갈무리 픽셀 글꼴이라 12의 배수 크기(12, 24, 36)만 쓴다.

local Fonts = require("src.core.fonts")

local Hud = {}

local BAR_H = 36

-- 0 ~ areaW 가운데에 글자 쓰기
local function centered(str, font, areaW, y)
  love.graphics.setFont(font)
  love.graphics.print(str, (areaW - font:getWidth(str)) / 2, y)
end

-- info: gold, lives, maxLives, wave, maxWaves, waveState, timer,
--       soldiers, maxSoldiers, gameState, areaW, areaH, banner
function Hud.draw(info)
  local W, H = info.areaW, info.areaH
  local mid, big = Fonts.get(24), Fonts.get(36, "bold")

  -- 위쪽 상태 줄
  love.graphics.setColor(0, 0, 0, 0.45)
  love.graphics.rectangle("fill", 0, 0, W, BAR_H)
  love.graphics.setFont(mid)
  local items = {
    { string.format("%dG", info.gold), { 0.98, 0.80, 0.25 } },
    { string.format("목숨 %d/%d", info.lives, info.maxLives), { 0.95, 0.45, 0.45 } },
    { string.format("웨이브 %d/%d", info.wave, info.maxWaves), { 1, 1, 1 } },
    { string.format("병사 %d/%d", info.soldiers, info.maxSoldiers), { 0.6, 0.85, 1 } },
  }
  local x = 14
  for _, it in ipairs(items) do
    love.graphics.setColor(it[2])
    love.graphics.print(it[1], x, 6)
    x = x + mid:getWidth(it[1]) + 30
  end

  -- 쉬는 시간 카운트다운
  if info.gameState == "playing" and info.waveState == "break" then
    love.graphics.setColor(1, 1, 1, 0.9)
    centered(string.format("웨이브 %d", info.wave + 1), big, W, H * 0.3)
    love.graphics.setColor(1, 1, 1, 0.6)
    centered(string.format("%d초 후 시작", math.ceil(info.timer)), mid, W, H * 0.3 + 48)
  end

  -- 웨이브 클리어 같은 잠깐 뜨는 문구
  if info.banner then
    love.graphics.setColor(0.98, 0.85, 0.4)
    centered(info.banner, mid, W, H * 0.3 + 84)
  end

  -- 게임 오버 / 승리
  if info.gameState ~= "playing" then
    local fullW = love.graphics.getWidth()
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", 0, 0, fullW, H)
    if info.gameState == "over" then
      love.graphics.setColor(0.95, 0.35, 0.35)
      centered("게임 오버", big, fullW, H * 0.38)
    else
      love.graphics.setColor(0.98, 0.85, 0.35)
      centered("승리!", big, fullW, H * 0.38)
    end
    love.graphics.setColor(1, 1, 1, 0.8)
    centered("R을 눌러 다시 시작", mid, fullW, H * 0.38 + 56)
  end

  love.graphics.setFont(Fonts.get(12))
end

return Hud
