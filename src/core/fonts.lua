-- 글꼴 관리. LÖVE 기본 글꼴은 한글이 없어서 갈무리(Galmuri11) 픽셀 글꼴을 쓴다.
-- 픽셀 글꼴은 12의 배수 크기(12, 24, 36)에서만 선명하다. 다른 크기는 글자가 뭉개진다.
-- 라이선스: SIL OFL 1.1 (assets/fonts/Galmuri-OFL.txt)

local Fonts = {}

local FILES = {
  regular = "assets/fonts/Galmuri11.ttf",
  bold = "assets/fonts/Galmuri11-Bold.ttf",
}

local cache = {}

-- Fonts.get(24, "bold") 처럼 쓴다. 같은 크기는 한 번만 만들어 재사용한다.
function Fonts.get(size, weight)
  weight = weight or "regular"
  local key = weight .. size
  if not cache[key] then
    local font = love.graphics.newFont(FILES[weight], size)
    font:setFilter("nearest", "nearest")   -- 픽셀 경계를 흐리게 보간하지 않는다
    cache[key] = font
  end
  return cache[key]
end

return Fonts
