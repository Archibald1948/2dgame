-- 적 능력치.
--   hp: 체력, atk: 공격력, speed: 이동 속도(px/초), cooldown: 공격 간격(초)
--   radius: 몸 크기, reward: 처치 골드, damage: 성벽에 닿았을 때 깎는 목숨

return {
  slime  = { hp = 30,  atk = 6,  speed = 38, cooldown = 1.0, radius = 12, reward = 5,   damage = 1, color = { 0.80, 0.32, 0.45 } },
  runner = { hp = 18,  atk = 4,  speed = 80, cooldown = 0.7, radius = 9,  reward = 4,   damage = 1, color = { 0.95, 0.55, 0.25 } },
  brute  = { hp = 120, atk = 14, speed = 24, cooldown = 1.3, radius = 17, reward = 15,  damage = 2, color = { 0.52, 0.36, 0.62 } },
  boss   = { hp = 700, atk = 25, speed = 18, cooldown = 1.5, radius = 28, reward = 100, damage = 5, color = { 0.85, 0.18, 0.20 } },
}
