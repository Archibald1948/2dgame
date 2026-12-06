-- 게임 전체 밸런스 값. 난이도 조절은 대부분 이 파일에서 한다.

return {
  startGold = 100,          -- 시작 골드
  spinCost = 10,            -- 슬롯 1회 비용
  lives = 10,               -- 성벽 목숨
  maxSoldiers = 30,         -- 병사 최대 수
  startingUnits = { "spear", "shield", "bow" },  -- 시작 병사 (symbols.lua 의 id)

  maxWaves = 10,            -- 이 웨이브까지 막으면 승리
  firstBreak = 6,           -- 첫 웨이브 전 준비 시간(초)
  breakTime = 5,            -- 웨이브 사이 쉬는 시간(초)
  waveBonusBase = 40,       -- 웨이브 클리어 보상 = base + perWave * 웨이브 번호
  waveBonusPerWave = 10,
  enemyHpGrowth = 0.15,     -- 웨이브마다 적 체력 증가율 (0.15 = 15%)
}
