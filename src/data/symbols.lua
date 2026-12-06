-- 슬롯 심볼과, 그 심볼이 당첨됐을 때 나오는 병사 정의.
--   unit: units.lua 의 능력치 키, name/role: 화면에 보이는 한글 이름과 역할
-- 밸런스나 종류를 바꿀 때는 이 파일만 고치면 된다.

return {
  { id = "spear",  unit = "Spearman", name = "창병",   role = "근접",   color = { 0.90, 0.35, 0.30 }, shape = "triangle" },
  { id = "shield", unit = "Guardian", name = "방패병", role = "탱커",   color = { 0.35, 0.55, 0.95 }, shape = "square" },
  { id = "bow",    unit = "Archer",   name = "궁수",   role = "원거리", color = { 0.40, 0.80, 0.45 }, shape = "circle" },
  { id = "gem",    unit = "Mage",     name = "마법사", role = "범위",   color = { 0.30, 0.85, 0.85 }, shape = "diamond" },
  { id = "coin",   unit = "Paladin",  name = "성기사", role = "균형",   color = { 0.98, 0.80, 0.25 }, shape = "ring" },
}
