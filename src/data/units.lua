-- 병사 능력치. 이름은 src/data/symbols.lua 의 unit 값과 같아야 한다.
--   hp: 체력, atk: 공격력, cooldown: 공격 간격(초), speed: 이동 속도(px/초)
--   range: 사거리(px). 두 몸의 가장자리 사이 거리 기준. 근접은 18 이하로 둬야
--          적이 "붙었다"고 느끼고 멈춰 싸운다 (enemy.lua 의 CONTACT 참고)
--   projectile: 원거리 공격 투사체 종류(없으면 근접), splash: 범위 공격 반경(px)

return {
  Spearman = { hp = 60,  atk = 12, range = 18,  cooldown = 0.8, speed = 110 },
  Guardian = { hp = 150, atk = 6,  range = 6,   cooldown = 1.0, speed = 90 },
  Archer   = { hp = 35,  atk = 9,  range = 160, cooldown = 0.9, speed = 100, projectile = "arrow" },
  Mage     = { hp = 30,  atk = 14, range = 140, cooldown = 1.4, speed = 90,  projectile = "orb", splash = 45 },
  Paladin  = { hp = 90,  atk = 10, range = 10,  cooldown = 0.9, speed = 105 },
}
