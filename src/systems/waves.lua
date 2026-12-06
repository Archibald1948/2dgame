-- 웨이브 관리: 쉬는 시간 → 적 순서대로 내보내기 → 다 잡으면 보상 → 다시 쉬는 시간
--
-- 상태: "break"(쉬는 중) → "fighting"(전투 중) → "break" ... → "done"(마지막 웨이브 클리어)

local B = require("src.data.balance")

local Waves = {}
Waves.__index = Waves

-- n번째 웨이브에 나올 적 목록
local function composition(n)
  local list = {}
  for i = 1, 4 + 2 * n do
    if n >= 5 and i % 5 == 0 then
      table.insert(list, "brute")
    elseif n >= 3 and i % 3 == 0 then
      table.insert(list, "runner")
    else
      table.insert(list, "slime")
    end
  end
  if n % 5 == 0 then table.insert(list, "boss") end
  return list
end

-- 적이 나오는 간격(초): 웨이브가 올라갈수록 촘촘해진다
local function interval(n)
  return math.max(0.35, 1.2 - n * 0.07)
end

-- hooks.spawn(kind): 적 하나 만들기
-- hooks.alive(): 지금 살아 있는 적 수
-- hooks.clear(n): n번째 웨이브를 막았을 때
function Waves.new(hooks)
  local self = setmetatable({}, Waves)
  self.hooks = hooks
  self.state = "break"
  self.wave = 0
  self.timer = B.firstBreak
  self.queue = {}
  self.spawnTimer = 0
  return self
end

function Waves:update(dt)
  if self.state == "break" then
    self.timer = self.timer - dt
    if self.timer <= 0 then
      self.wave = self.wave + 1
      self.queue = composition(self.wave)
      self.spawnTimer = 0
      self.state = "fighting"
    end
  elseif self.state == "fighting" then
    self.spawnTimer = self.spawnTimer - dt
    if self.spawnTimer <= 0 and #self.queue > 0 then
      self.hooks.spawn(table.remove(self.queue, 1))
      self.spawnTimer = interval(self.wave)
    end
    if #self.queue == 0 and self.hooks.alive() == 0 then
      self.hooks.clear(self.wave)
      if self.wave >= B.maxWaves then
        self.state = "done"
      else
        self.state = "break"
        self.timer = B.breakTime
      end
    end
  end
end

return Waves
