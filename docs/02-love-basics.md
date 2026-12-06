# LÖVE 엔진 기초

LÖVE는 **에디터가 없는** 2D 게임 프레임워크입니다. 유니티처럼 화면에 물체를 끌어다 놓는 대신, 모든 것을 코드로 씁니다. 그래서 AI에게 코드를 맡기기 좋습니다. 대표작은 *Balatro*, *Slotbound*입니다.

## 실행 방식

```bash
love .          # 현재 폴더를 게임으로 실행
love ~/my-game  # 다른 폴더 실행
```

LÖVE는 폴더 안의 `main.lua`를 찾아 실행합니다. `conf.lua`가 있으면 그보다 먼저 읽습니다.

## 게임 루프: 핵심 중의 핵심

게임은 "화면을 1초에 60번쯤 다시 그리는 프로그램"입니다. LÖVE는 정해진 이름의 함수를 만들어 두면 알맞은 때에 대신 불러 줍니다(콜백).

```
conf.lua: love.conf(t)        창 크기, 제목 설정 (맨 처음 한 번)
        ↓
love.load()                    게임 준비 (한 번)
        ↓
┌─→ love.update(dt)            상태 계산: 위치 이동, 충돌, 타이머
│         ↓
│   love.draw()                화면 그리기
│         ↓
└── (다음 프레임, 초당 약 60번 반복)

이벤트가 생기면 그때그때:
love.keypressed(key, scancode)   키를 누른 순간 한 번
love.mousepressed(x, y, button)  마우스 클릭
```

**규칙**: 계산은 `update`, 그리기는 `draw`에서 합니다. `draw`에서 위치를 바꾸거나 `update`에서 그리면 안 됩니다.

## dt(delta time): 컴퓨터 속도와 상관없이 같은 속도로

`dt`는 **지난 프레임 이후 흐른 시간(초)**입니다. 60fps면 약 0.0167입니다.

```lua
box.x = box.x + 250 * dt   -- 1초에 250px 이동
```

`dt`를 곱하지 않고 `box.x = box.x + 4`처럼 쓰면, 빠른 컴퓨터(144fps)에서는 게임이 두 배 넘게 빨라집니다. **움직이는 값에는 항상 `dt`를 곱합니다.**

## 좌표계

```
(0,0) ──────────→ x 증가
  │
  │     화면
  │
  ↓ y 증가          (1024, 640)
```

- 원점은 **왼쪽 위**입니다.
- **y는 아래로 갈수록 커집니다.** 수학 그래프와 반대입니다. 그래서 위로 가려면 `y`를 빼야 합니다.

## 그리기: 순서가 곧 겹치는 순서

```lua
function love.draw()
  love.graphics.setColor(1, 0.8, 0.2)              -- 이후 그리는 모든 것의 색
  love.graphics.rectangle("fill", x, y, w, h)      -- 채운 사각형
  love.graphics.rectangle("line", x, y, w, h)      -- 테두리만
  love.graphics.circle("fill", cx, cy, radius)
  love.graphics.line(x1, y1, x2, y2)
  love.graphics.polygon("fill", x1,y1, x2,y2, x3,y3)  -- 삼각형 등
  love.graphics.print("text", x, y)
end
```

- 먼저 그린 것이 아래에 깔리고, 나중에 그린 것이 위에 덮입니다. 우리 코드도 격자, 돌, 잔상, 상자 순서로 그립니다.
- **색은 0~1 사이 값**입니다. 0~255가 아닙니다. `setColor(r, g, b, a)`에서 `a`는 투명도입니다(0 = 투명, 1 = 불투명).
- `setColor`는 바꿀 때까지 계속 유지됩니다. 그래서 그릴 때마다 색을 먼저 정합니다.
- **기본 글꼴은 한글을 지원하지 않습니다.** 그냥 한글을 쓰면 네모(□)로 깨집니다. 그래서 이 프로젝트는 한글 픽셀 글꼴 **갈무리(Galmuri11)**를 `assets/fonts/`에 넣고 `src/core/fonts.lua`에서 불러옵니다.

```lua
local font = love.graphics.newFont("assets/fonts/Galmuri11.ttf", 24)
font:setFilter("nearest", "nearest")   -- 픽셀 글꼴은 보간 없이
love.graphics.setFont(font)
```

- **픽셀 글꼴은 12의 배수 크기(12, 24, 36)에서만 선명합니다.** 직접 찍어 보니 13, 16, 18px에서는 글자가 뭉개졌습니다.
- 글꼴은 만드는 데 시간이 걸리니 `draw` 안에서 매번 `newFont`하지 말고, 한 번 만들어 재사용합니다(`Fonts.get`이 그렇게 합니다).
- 갈무리는 SIL 오픈 폰트 라이선스(OFL)라 게임에 넣어 판매해도 됩니다. 단, 라이선스 파일(`assets/fonts/Galmuri-OFL.txt`)을 함께 배포해야 합니다.

## 입력: key와 scancode

| 방식 | 기준 | 한글 자판일 때 |
|---|---|---|
| `love.keyboard.isDown("w")` | 키에 찍힌 **글자** | `ㅈ`로 들어와서 인식 안 됨 |
| `love.keyboard.isScancodeDown("w")` | 키보드의 **물리적 위치** | 같은 자리 키라서 인식됨 |

방향키나 WASD처럼 **위치가 중요한 키는 scancode**를 씁니다. 반대로 채팅처럼 실제 글자가 필요하면 `love.textinput`을 씁니다.

- "누르고 있는 동안"은 `update`에서 `isScancodeDown`으로 확인합니다(이동).
- "누른 순간 한 번"은 `love.keypressed`에서 처리합니다(슬롯 돌리기, 종료).

## 자주 쓰는 모듈

| 모듈 | 하는 일 |
|---|---|
| `love.graphics` | 그리기, 이미지, 글꼴 |
| `love.keyboard`, `love.mouse` | 입력 |
| `love.audio` | 효과음, 음악 |
| `love.math` | 난수 (`love.math.random`), 보간 |
| `love.filesystem` | 파일 읽기, 세이브 데이터 저장 |
| `love.window` | 창 크기, 전체 화면 |
| `love.physics` | 물리 엔진(Box2D) |

함수가 궁금하면 위키에서 이름으로 검색하면 됩니다. 예: https://love2d.org/wiki/love.graphics.rectangle

## 오류가 나면

코드에 오류가 있으면 게임 대신 **파란 오류 화면**이 뜹니다. 몇 번째 줄인지(`main.lua:42`)와 이유가 적혀 있으니, 그 화면을 그대로 AI에게 보여 주면 됩니다.
