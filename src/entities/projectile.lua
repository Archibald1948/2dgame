-- 투사체: 궁수의 화살, 마법사의 마법 구슬. 목표를 따라 날아가 맞으면 데미지.
-- 목표가 먼저 죽으면 마지막 위치까지 날아가서 사라진다.

local Combat = require("src.systems.combat")

local Projectile = {}
Projectile.__index = Projectile

local SPEED = 420   -- px/초

-- kind: "arrow" 또는 "orb", splash: 범위 반경(없으면 단일 대상)
function Projectile.new(x, y, target, dmg, kind, splash)
  local self = setmetatable({}, Projectile)
  self.x, self.y = x, y
  self.target = target
  self.tx, self.ty = target.x, target.y
  self.dmg, self.kind, self.splash = dmg, kind, splash
  self.angle = 0
  return self
end

function Projectile:update(dt, enemies, fx)
  if not self.target.dead then
    self.tx, self.ty = self.target.x, self.target.y
  end
  local dx, dy = self.tx - self.x, self.ty - self.y
  local d = math.sqrt(dx * dx + dy * dy)
  local step = SPEED * dt

  if d <= step then
    -- 명중
    if self.splash then
      for _, e in ipairs(enemies) do
        if not e.dead and Combat.dist(self.tx, self.ty, e.x, e.y) <= self.splash + e.radius then
          Combat.damage(e, self.dmg, fx)
        end
      end
      fx:puff(self.tx, self.ty, { 0.4, 0.9, 0.9 }, self.splash * 0.5)
    elseif not self.target.dead then
      Combat.damage(self.target, self.dmg, fx)
    end
    self.dead = true
  else
    self.x = self.x + dx / d * step
    self.y = self.y + dy / d * step
    self.angle = math.atan2(dy, dx)
  end
end

function Projectile:draw()
  if self.kind == "arrow" then
    local len = 12
    love.graphics.setColor(0.9, 0.85, 0.7)
    love.graphics.setLineWidth(2)
    love.graphics.line(self.x - math.cos(self.angle) * len, self.y - math.sin(self.angle) * len, self.x, self.y)
    love.graphics.setLineWidth(1)
  else
    love.graphics.setColor(0.3, 0.85, 0.85, 0.35)
    love.graphics.circle("fill", self.x, self.y, 9)
    love.graphics.setColor(0.7, 1, 1)
    love.graphics.circle("fill", self.x, self.y, 4)
  end
end

return Projectile
