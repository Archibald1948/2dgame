-- 시각 효과: 떠오르는 글자(데미지, 골드)와 퍼지는 고리(타격, 죽음)

local Effects = {}
Effects.__index = Effects

local TEXT_LIFE = 0.7
local PUFF_LIFE = 0.35

function Effects.new()
  return setmetatable({ items = {} }, Effects)
end

function Effects:text(x, y, str, color)
  table.insert(self.items, { kind = "text", x = x, y = y, str = str,
    color = color or { 1, 1, 1 }, t = 0, life = TEXT_LIFE })
end

function Effects:puff(x, y, color, r)
  table.insert(self.items, { kind = "puff", x = x, y = y, r = r or 12,
    color = color or { 1, 1, 1 }, t = 0, life = PUFF_LIFE })
end

function Effects:update(dt)
  for i = #self.items, 1, -1 do
    local it = self.items[i]
    it.t = it.t + dt
    if it.t >= it.life then table.remove(self.items, i) end
  end
end

function Effects:draw()
  local font = love.graphics.getFont()
  for _, it in ipairs(self.items) do
    local k = it.t / it.life          -- 0 → 1 진행도
    local c = it.color
    if it.kind == "text" then
      love.graphics.setColor(c[1], c[2], c[3], 1 - k * k)
      local w = font:getWidth(it.str)
      love.graphics.print(it.str, it.x - w / 2, it.y - 30 * k)
    else
      love.graphics.setColor(c[1], c[2], c[3], 0.8 * (1 - k))
      love.graphics.setLineWidth(3)
      love.graphics.circle("line", it.x, it.y, it.r * (1 + 1.5 * k))
      love.graphics.setLineWidth(1)
    end
  end
end

return Effects
