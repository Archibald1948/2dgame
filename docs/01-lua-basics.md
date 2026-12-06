# Lua 핵심 문법

LÖVE는 **Lua 5.1**(정확히는 LuaJIT)을 씁니다. Lua는 작고 단순한 언어라, 다른 언어를 해 봤다면 아래의 "다른 점"만 알면 바로 읽을 수 있습니다.

## 다른 언어와 가장 다른 점

| 항목 | Lua | 흔한 언어(JS, Python 등) |
|---|---|---|
| 배열 시작 번호 | **1부터** | 0부터 |
| 같지 않다 | `~=` | `!=` |
| 문자열 합치기 | `..` (`"a" .. "b"`) | `+` |
| 길이 | `#tbl`, `#str` | `len()`, `.length` |
| 주석 | `-- 한 줄`, `--[[ 여러 줄 ]]` | `//`, `#` |
| 블록 끝 | `end` | `}` 또는 들여쓰기 |
| 거짓으로 취급되는 값 | `nil`, `false` **둘뿐** | `0`, `""`도 거짓인 언어가 많음 |
| 논리 연산 | `and`, `or`, `not` | `&&`, `\|\|`, `!` |

`0`과 빈 문자열 `""`도 **참**입니다. 헷갈리기 쉬우니 주의하세요.

## 변수: 항상 `local`을 붙인다

```lua
local speed = 250   -- 이 파일(또는 블록) 안에서만 보이는 변수
speed2 = 250        -- local이 없으면 전역 변수가 된다 (실수의 원인)
```

`local`을 빼먹으면 조용히 전역 변수가 생깁니다. 우리 코드는 모든 변수에 `local`을 붙였습니다.

## 테이블: Lua의 유일한 자료구조

배열, 딕셔너리, 객체를 전부 **테이블** `{}` 하나로 표현합니다.

```lua
-- 딕셔너리(객체)처럼
local box = { x = 380, y = 280, size = 40 }
print(box.x)        -- 380
box.speed = 250     -- 나중에 필드 추가도 자유

-- 배열처럼 (1부터 시작!)
local trail = {}
table.insert(trail, 1, "a")   -- 맨 앞에 넣기
table.insert(trail, "b")      -- 맨 뒤에 넣기
print(trail[1], #trail)       -- a  2
table.remove(trail)           -- 맨 뒤 꺼내기
```

## 반복문

```lua
for i = 1, 10 do ... end          -- 1부터 10까지 (10 포함)
for i = 10, 1, -1 do ... end      -- 거꾸로
for gx = 0, 640, 40 do ... end    -- 40씩 증가

for i, v in ipairs(list) do ... end   -- 배열 순회 (번호, 값)
for k, v in pairs(tbl) do ... end     -- 딕셔너리 순회 (키, 값)
```

`_`는 "안 쓰는 값"이라는 관례입니다. 예: `for _, r in ipairs(rocks)`

## 함수

```lua
local function add(a, b)
  return a + b
end

-- 여러 값을 한 번에 돌려줄 수 있다
local w, h = love.graphics.getDimensions()
```

## 점(`.`)과 콜론(`:`)의 차이

`slot.lua`를 읽을 때 가장 헷갈리는 부분입니다.

```lua
slot:spin()        -- 아래와 완전히 같다
slot.spin(slot)    -- 자기 자신(self)을 첫 인자로 넘긴다
```

`:`로 정의한 함수 안에서는 `self`가 자동으로 생깁니다.

```lua
function Slot:spin()   -- function Slot.spin(self) 와 같다
  self.wins = {}
end
```

## 클래스 흉내: 메타테이블

Lua에는 `class` 문법이 없습니다. 대신 `slot.lua`처럼 이렇게 만듭니다.

```lua
local Slot = {}
Slot.__index = Slot          -- "없는 필드는 Slot에서 찾아라"

function Slot.new(x, y)      -- 생성자
  local self = setmetatable({}, Slot)
  self.x, self.y = x, y
  return self
end

function Slot:spin() ... end -- 메서드
```

`Slot.new()`로 만든 테이블에서 `spin`을 찾지 못하면 `Slot`에서 찾아 옵니다. 그래서 `slot:spin()`이 동작합니다. 지금은 "이게 클래스 만드는 공식"이라고만 기억해도 충분합니다.

## 모듈: `require`와 `return`

```lua
-- slot.lua 맨 끝
return Slot

-- main.lua 맨 위
local Slot = require("slot")   -- slot.lua를 실행해서 반환값을 받는다 (.lua는 생략)
```

## 그 밖에 우리 코드에 나오는 것

| 코드 | 뜻 |
|---|---|
| `a % b` | 나머지. 음수에도 항상 0 이상의 값이 나온다 (`-1 % 24 == 23`) |
| `math.floor(x)`, `math.ceil(x)` | 내림, 올림 |
| `math.max(a, b)`, `math.min(a, b)` | 큰 값, 작은 값 |
| `string.format("x: %d", x)` | C의 printf와 같다 |
| `unpack(tbl)` | 테이블을 풀어서 여러 인자로 넘긴다 |
| `x ^ 3` | 거듭제곱 |
