# 배포하기

다른 사람이 이 게임을 하게 만드는 방법입니다. 쉬운 것부터 순서대로 적었습니다.

| 방법 | 받는 사람이 할 일 | 난이도 | 추천 상황 |
|---|---|---|---|
| 1. `.love` 파일 | LÖVE를 직접 설치해야 함 | 아주 쉬움 | 개발자 친구에게 테스트 부탁 |
| 2. 웹 버전 (love.js) | 링크만 누르면 됨 | 쉬움 | **지인에게 가볍게 보여 줄 때** |
| 3. 실행 파일 (Windows/Mac) | 다운로드 후 실행 | 보통 | itch.io 배포, 데모 |
| 4. Steam | 스토어에서 구매/다운로드 | 어려움 | 정식 출시 |

---

## 1. `.love` 파일

`.love`는 **게임 폴더를 zip으로 묶고 확장자만 바꾼 파일**입니다.

```bash
cd ~/orca/2dgame
zip -9 -r ../2dgame.love . -x "*.git*" "docs/*" "*.md"
```

- `main.lua`가 zip **맨 바깥**에 있어야 합니다. 폴더째 묶으면(`2dgame/main.lua`) 실행되지 않습니다. 그래서 폴더 안에서 `.`을 묶습니다.
- 받은 사람은 LÖVE 11.5를 설치하고 파일을 더블클릭하거나 `love 2dgame.love`로 실행합니다.
- 단점: 상대도 LÖVE를 설치해야 합니다.

---

## 2. 웹 버전 (love.js): 링크 하나로 공유

[love.js](https://github.com/Davidobot/love.js)는 LÖVE 게임을 브라우저에서 돌아가게 바꿔 줍니다. 받는 사람은 **아무것도 설치하지 않아도 됩니다.**

### 만들기

```bash
# 1) 먼저 .love 파일을 만든다 (위 1번)
# 2) 웹용으로 변환 (Node.js 필요)
npx love.js -c -t "2dgame" ../2dgame.love ../2dgame-web
```

- `-c`: 호환 모드입니다. 대부분의 브라우저와 호스팅에서 문제없이 돌아가게 해 줍니다.
- `-t`: 브라우저 탭에 표시될 제목입니다.
- 결과로 `2dgame-web/` 폴더에 `index.html`과 게임 파일이 생깁니다.

### 내 컴퓨터에서 확인

`index.html`을 더블클릭하면 **동작하지 않습니다**(브라우저 보안 정책 때문). 간단한 서버로 열어야 합니다.

```bash
cd ../2dgame-web
python3 -m http.server 8000
# 브라우저에서 http://localhost:8000
```

### 인터넷에 올리기 (택 1)

- **itch.io** (게임 배포에 가장 많이 씀, 무료)
  1. https://itch.io 가입 → Upload new project
  2. Kind of project: **HTML**
  3. `2dgame-web` 폴더를 zip으로 묶어 업로드 → "This file will be played in the browser" 체크
  4. 화면 크기 1024 x 640 입력 → 저장하면 링크가 생김
- **GitHub Pages**: `2dgame-web` 내용을 저장소에 올리고 Settings → Pages에서 켜기
- **Vercel / Netlify**: 폴더를 끌어다 놓으면 바로 배포

### 주의할 점

- 브라우저라서 데스크톱보다 느릴 수 있고, 일부 기능(스레드, 일부 파일 저장 등)은 제한됩니다.
- 처음 로딩이 몇 초 걸립니다.

---

## 3. 실행 파일 만들기 (Windows / macOS)

받는 사람이 LÖVE 없이 더블클릭만으로 실행하게 만듭니다. 수동으로도 되지만, **makelove**라는 도구를 쓰면 명령 한 번으로 끝납니다.

### makelove로 한 번에 (추천)

```bash
pip3 install makelove
cd ~/orca/2dgame
makelove --init        # 설정 파일 makelove.toml 생성 (질문에 답하기)
makelove               # 빌드
```

`makelove.toml`의 `default_targets`에 `win64`, `macos`, `lovejs`를 넣으면 Windows, macOS, 웹 버전이 `makelove-build/` 폴더에 한꺼번에 만들어집니다. 문서: https://github.com/pfirsich/makelove

### 수동으로: Windows

1. https://love2d.org 에서 **Windows 64-bit zip**을 받아 풉니다.
2. `love.exe`와 `2dgame.love`를 합쳐 하나의 exe로 만듭니다.
   ```bash
   cat love.exe 2dgame.love > 2dgame.exe     # Mac/Linux에서
   copy /b love.exe+2dgame.love 2dgame.exe   # Windows에서
   ```
3. `2dgame.exe`와 같은 폴더에 들어 있던 **`.dll` 파일 전부**와 `license.txt`를 함께 넣고 zip으로 묶어 배포합니다. dll이 빠지면 실행되지 않습니다.

### 수동으로: macOS

1. `/Applications/love.app`을 복사해서 `2dgame.app`으로 이름을 바꿉니다.
2. `2dgame.love`를 `2dgame.app/Contents/Resources/` 안에 넣습니다.
3. `2dgame.app/Contents/Info.plist`에서 다음을 고칩니다.
   - `CFBundleIdentifier` → `com.내이름.2dgame`
   - `CFBundleName` → `2dgame`
   - `UTExportedTypeDeclarations` 항목은 통째로 지웁니다.
4. zip으로 묶어 배포합니다.

**macOS 경고 문제**: Apple 개발자 서명(연 99달러)과 공증(notarization)을 하지 않으면, 받는 사람 맥에서 "확인되지 않은 개발자" 경고가 뜹니다. 우리가 LÖVE를 설치할 때 겪은 것과 같습니다. 지인 테스트라면 "시스템 설정 → 개인정보 보호 및 보안 → 그래도 열기"를 안내하면 됩니다. 정식 배포라면 서명과 공증을 해야 합니다.

---

## 4. Steam 출시 (나중에)

슬롯바운드가 간 길입니다. 개발자 인터뷰를 참고하면 순서는 대략 이렇습니다.

1. **Steamworks 가입**: 게임 하나당 등록비 100달러(나중에 매출이 나면 돌려받음), 세금과 계좌 정보 입력
2. **스토어 페이지 먼저 공개**: 출시 몇 달 전에 열어서 **위시리스트**를 모읍니다(슬롯바운드는 출시 전 14만).
3. **무료 데모 공개**: 슬롯바운드는 데모가 스팀 데모 순위 2위에 오르며 알고리즘을 탔습니다. "다음엔 뭐가 나올까" 궁금하게 끝내는 게 핵심이었습니다.
4. **빌드 업로드**: 3번의 Windows/macOS 빌드를 SteamPipe(Steamworks의 업로드 도구)로 올립니다.
5. **Steam 심사**를 거쳐 출시합니다.

Steam용 기능(업적, 클라우드 저장 등)을 넣으려면 [luasteam](https://github.com/uspgamedev/luasteam) 같은 라이브러리를 씁니다.

---

## 처음이라면 이 순서를 추천

1. 지금은 **웹 버전 + itch.io**로 링크를 만들어 지인에게 공유합니다. 받는 사람이 아무것도 설치하지 않아도 되는 게 가장 큰 장점입니다.
2. 게임이 커지면 **makelove**로 Windows와 macOS 실행 파일도 만듭니다.
3. 정말 재밌어지면 Steam 페이지를 열고 데모를 냅니다.
