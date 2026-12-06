# 2dgame 문서

LÖVE(love2d)와 Lua를 처음 접하는 사람을 위한 문서입니다. 프로그래밍 경험은 있다고 가정하고, Lua와 LÖVE만의 특징 위주로 설명합니다.

## 읽는 순서

1. [Lua 핵심 문법](01-lua-basics.md): 다른 언어와 다른 점만 빠르게
2. [LÖVE 엔진 기초](02-love-basics.md): 게임 루프, 좌표, 그리기, 입력
3. [프로젝트 구조](03-project-structure.md): 폴더를 어떻게, 왜 나눴는지 (Next.js와 비교)
4. [코드 둘러보기](04-code-walkthrough.md): 파일과 함수가 각각 하는 일
5. [배포하기](05-deploy.md): 다른 사람이 게임을 하게 만드는 방법

## 빠른 실행

```bash
cd ~/orca/2dgame
love .
```

| 키 | 동작 |
|---|---|
| WASD / 화살표 | 지휘관(노란 상자) 이동. 병사들이 따라옴. 한글 자판이어도 동작 |
| SPACE | 슬롯 돌리기(10G). 줄이 맞으면 병사 소환 |
| R | 게임 오버/승리 후 재시작 |
| ESC | 종료 |

**목표**: 위에서 몰려오는 적이 아래 성벽에 닿지 못하게 막으면서 10웨이브를 버티면 승리입니다. 적을 잡으면 골드가 생기고, 그 골드로 슬롯을 돌려 병사를 늘립니다.

## 파일 구성

```
2dgame/
├── main.lua          진입점
├── conf.lua          창 설정
├── src/
│   ├── scenes/       화면 (battle.lua)
│   ├── entities/     지휘관, 병사, 적, 투사체
│   ├── systems/      전투 계산, 웨이브, 효과
│   ├── ui/           슬롯, 도형, HUD
│   ├── world/        필드 바닥, 성벽
│   ├── core/         키 입력
│   └── data/         심볼, 병사/적 능력치, 난이도
├── assets/fonts/     한글 픽셀 글꼴 갈무리 (SIL OFL)
└── docs/             지금 보고 있는 문서
```

자세한 설명은 [프로젝트 구조](03-project-structure.md)에 있습니다.

## 참고 링크

- LÖVE 공식 위키(함수 사전): https://love2d.org/wiki/Main_Page
- Lua 5.1 레퍼런스: https://www.lua.org/manual/5.1/
