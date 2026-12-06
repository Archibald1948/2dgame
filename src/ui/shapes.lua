-- 심볼 모양 그리기. 슬롯 칸과 병사가 같은 모양을 쓰도록 한 곳에 모았다.
-- 색은 호출하는 쪽에서 먼저 setColor 한다.

local Shapes = {}

-- (cx, cy)를 중심으로 반지름 r 크기의 도형을 그린다
function Shapes.draw(shape, cx, cy, r)
  if shape == "triangle" then
    love.graphics.polygon("fill", cx, cy - r, cx + r, cy + r * 0.8, cx - r, cy + r * 0.8)
  elseif shape == "square" then
    love.graphics.rectangle("fill", cx - r * 0.85, cy - r * 0.85, r * 1.7, r * 1.7, r * 0.25)
  elseif shape == "circle" then
    love.graphics.circle("fill", cx, cy, r * 0.9)
  elseif shape == "diamond" then
    love.graphics.polygon("fill", cx, cy - r, cx + r, cy, cx, cy + r, cx - r, cy)
  elseif shape == "ring" then
    love.graphics.setLineWidth(math.max(2, r * 0.25))
    love.graphics.circle("line", cx, cy, r * 0.75)
    love.graphics.setLineWidth(1)
  end
end

return Shapes
