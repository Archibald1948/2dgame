# 프로젝트 구조

## LÖVE에는 정해진 구조가 없다

Next.js는 **프레임워크**라서 폴더 규칙이 정해져 있습니다. 예를 들어 `app/` 아래 폴더 위치가 곧 페이지 주소가 됩니다. LÖVE는 **라이브러리에 가까워서** 규칙이 거의 없습니다.

| | Next.js | LÖVE |
|---|---|---|
| 성격 | 프레임워크: 정해진 틀이 있음 | 라이브러리에 가까움: 틀이 없음 |
| 필수 규칙 | `app/`, `pages/` 등 여러 개 | **맨 바깥에 `main.lua`** 하나뿐 (`conf.lua`는 선택) |
| 구조 | 프레임워크가 정해 줌 | 개발자가 직접 정함 |
| 패키지 관리 | npm | 사실상 없음. 라이브러리 `.lua` 파일을 복사해 넣음 |

비유하자면 Next.js보다 **Express**에 가깝습니다. 파일 하나로 시작해도 되고, 커지면 직접 폴더를 나눕니다.

## `require`로 폴더 나누기

`require`에서 **점(`.`)이 폴더 구분자**입니다. 경로는 항상 **프로젝트 맨 바깥(main.lua가 있는 곳) 기준**입니다.

```lua
local Slot = require("src.ui.slot")        -- src/ui/slot.lua
local Soldier = require("src.entities.soldier")  -- src/entities/soldier.lua
```

- `.lua` 확장자는 쓰지 않습니다.
- 같은 파일을 여러 곳에서 `require`해도 **처음 한 번만 실행**되고, 그 뒤로는 저장된 결과를 돌려줍니다.

## 이 프로젝트의 구조

```
2dgame/
├── main.lua              진입점. LÖVE 콜백을 현재 화면(scene)에 넘겨주기만 함
├── conf.lua              창 크기, 제목
├── src/
│   ├── scenes/           화면 단위 (Next.js의 페이지에 해당)
│   │   └── battle.lua      전투 화면: 필드 + 슬롯 + 병사 소환
│   ├── entities/         게임 속에서 움직이는 물체
│   │   ├── commander.lua   지휘관(노란 상자)
│   │   └── soldier.lua     병사
│   ├── ui/               화면에 붙은 조작/표시 요소
│   │   ├── slot.lua        3x3 슬롯머신
│   │   └── shapes.lua      심볼 도형 그리기 (슬롯과 병사가 같이 씀)
│   ├── world/            배경, 지형
│   │   └── field.lua       격자 바닥과 돌
│   ├── core/             게임 내용과 상관없는 공용 도구
│   │   └── input.lua       키 입력(scancode) 도우미
│   └── data/             밸런스 수치, 목록 (코드 없이 값만)
│       └── symbols.lua     심볼 5종과 각각 소환되는 병사
└── docs/                 문서
```

### 폴더별 역할

| 폴더 | 들어가는 것 | 판단 기준 |
|---|---|---|
| `scenes/` | 타이틀, 전투, 상점, 결과 화면 | "화면이 통째로 바뀌는 단위인가?" |
| `entities/` | 병사, 적, 투사체 | "필드 위에서 움직이고 여러 개 생기는가?" |
| `ui/` | 슬롯, 버튼, 체력바 | "플레이어가 보거나 누르는 화면 요소인가?" |
| `world/` | 바닥, 지형, 장애물 | "배경처럼 깔려 있는가?" |
| `core/` | 입력, 화면 전환, 수학 도구 | "다른 게임에 그대로 가져가도 쓸 수 있는가?" |
| `data/` | 유닛 스탯, 심볼 목록, 웨이브 구성 | "숫자와 목록뿐인가?" (밸런스 조정은 여기만 고친다) |

### 앞으로 생길 폴더

| 폴더 | 언제 |
|---|---|
| `src/systems/` | 전투 계산, 시너지, 웨이브 관리처럼 **여러 물체에 걸친 규칙**이 생길 때 |
| `lib/` | 외부 라이브러리를 쓸 때 (예: [classic](https://github.com/rxi/classic) 클래스, [hump](https://github.com/vrld/hump) 화면 전환과 타이머) |
| `assets/images/`, `assets/sounds/`, `assets/fonts/` | 이미지, 효과음, 한글 글꼴을 넣을 때 |

## 화면(scene) 구조

LÖVE에는 "페이지" 개념이 없습니다. 그래서 `main.lua`는 **지금 화면 하나에 콜백을 넘겨주는 역할**만 합니다.

```lua
-- main.lua
local scene = require("src.scenes.battle")

function love.update(dt) scene.update(dt) end
function love.draw()     scene.draw()     end
```

각 화면 파일은 `load`, `update`, `draw`, `keypressed`를 가진 테이블을 돌려줍니다. 나중에 타이틀 화면이 생기면 `scene` 변수를 바꿔 끼우는 함수(화면 전환)만 추가하면 됩니다.

## 모듈 사이의 관계

```
main.lua
  └─ scenes/battle.lua
       ├─ world/field.lua
       ├─ entities/commander.lua ── core/input.lua
       ├─ entities/soldier.lua ──── ui/shapes.lua
       └─ ui/slot.lua ───────────── ui/shapes.lua, data/symbols.lua
```

**규칙**: 화살표는 위에서 아래로만 흐릅니다. 예를 들어 `slot.lua`는 병사를 모릅니다. 당첨되면 `onWin` 함수를 불러 "당첨됐어요"라고 알리기만 하고, 병사를 만드는 일은 `battle.lua`가 합니다. 이렇게 하면 슬롯을 다른 화면에 그대로 가져다 써도 문제가 없습니다.
