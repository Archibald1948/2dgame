-- 전투 공용 도구: 거리, 가장 가까운 대상 찾기, 데미지 주기

local Combat = {}

function Combat.dist(x1, y1, x2, y2)
  local dx, dy = x2 - x1, y2 - y1
  return math.sqrt(dx * dx + dy * dy)
end

-- list 중 (x, y)에서 maxDist 안에 있는 가장 가까운 살아 있는 대상
function Combat.nearest(list, x, y, maxDist)
  local best, bestD = nil, maxDist or math.huge
  for _, e in ipairs(list) do
    if not e.dead then
      local d = Combat.dist(x, y, e.x, e.y)
      if d <= bestD then best, bestD = e, d end
    end
  end
  return best, bestD
end

-- 데미지를 주고 숫자를 띄운다. color는 숫자 색(없으면 흰색)
function Combat.damage(target, amount, fx, color)
  if target.dead then return end
  target:hit(amount)
  if fx then
    fx:text(target.x, target.y - (target.radius or 11) - 8, tostring(amount), color)
  end
end

return Combat
