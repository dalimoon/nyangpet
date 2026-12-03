<p align="center">
  <img src="assets/icon_1024.png" width="160" alt="냥펫 아이콘">
</p>

<h1 align="center">냥펫 NyangPet</h1>

<p align="center">맥 화면 아래를 어슬렁거리는 도트 친구.<br>Claude에 말을 걸어주고, Claude Code가 일을 끝내면 알려줘요.</p>

<p align="center">
  <img src="assets/demo.gif" width="420" alt="걸어다니는 고양이와 포메라니안">
</p>

## 하는 일

<p align="center">
  <img src="assets/states.png" width="600" alt="상태별 모습: 평소, Claude에 입력 중, Claude Code 작업 중, 작업 완료, 승인 필요">
</p>

| 상태 | 모습 |
|---|---|
| 평소 | Dock 위를 산책하다가 앉아서 눈을 깜빡이고, 가끔 꾸벅꾸벅 졸아요. |
| Claude에 입력 중 | Claude 앱에서 타이핑하면 노트북을 꺼내 같이 타닥타닥 쳐요. |
| Claude Code 작업 중 | 노트북 화면에 차트가 움직이고 머리 위에 생각 중 점이 떠요. |
| 작업 완료 | 하트를 띄우며 폴짝폴짝 뛰고 "다 됐어요!" 말풍선과 소리로 알려줘요. |
| 승인 필요 | 느낌표를 띄우고 말풍선에 **허용 / 거절** 버튼을 보여줘요. 바로 눌러서 승인할 수 있어요. |

- **마우스 올리기:** 말풍선 입력창이 떠요. 적고 엔터를 누르면 Claude에 새 채팅으로 보내요.
- **클릭:** Claude 데스크톱 앱을 열어요(없으면 claude.ai).
- **드래그:** 원하는 곳으로 옮길 수 있어요. 놓으면 바닥으로 떨어져요.
- **캐릭터:** 메뉴 막대 🐾 → 캐릭터에서 오렌지 고양이와 흰 포메라니안 중에 고를 수 있어요.

## 설치

macOS 13 이상, 애플 실리콘과 인텔 맥 모두 지원해요.

### 방법 1. 앱 받기

1. [Releases](https://github.com/dalimoon/nyangpet/releases/latest)에서 `NyangPet.zip`을 받아요.
2. 압축을 풀고 `NyangPet.app`을 응용 프로그램 폴더로 옮겨요.
3. 더블클릭해서 열어요.

#### 처음 열 때 "확인되지 않은 개발자" 경고가 뜨면

냥펫은 Apple 공증을 받지 않은 개인 프로젝트라서 처음 한 번 경고가 떠요.

1. 경고 창에서 **완료**를 눌러 닫아요.
2. **시스템 설정 → 개인정보 보호 및 보안**으로 가서 아래로 스크롤해요.
3. "NyangPet이(가) 차단되었습니다" 옆의 **그래도 열기**를 눌러요.

### 방법 2. 터미널 한 줄 (경고 없음)

내 맥에서 직접 빌드해서 보안 경고 없이 바로 실행돼요. Xcode 커맨드라인 도구가 필요하고, 없으면 설치 창이 먼저 떠요.

```bash
curl -fsSL https://raw.githubusercontent.com/dalimoon/nyangpet/main/install.sh | bash
```

## 설정

### 말풍선 자동 전송

기본으로는 말풍선에 적은 글을 Claude 새 채팅 **입력창에 채워 두기만** 하고, 보내기는 직접 눌러요. 엔터까지 자동으로 누르게 하려면:

1. 🐾 메뉴 → **말풍선 자동 전송 켜기**
2. 시스템 설정의 **손쉬운 사용** 목록에서 NyangPet을 켜요.

> 냥펫을 새 버전으로 바꾸면 macOS가 다른 앱으로 인식해서 이 권한을 다시 켜야 할 수 있어요.

### Claude Code 연결 (작업 중·완료·승인)

[Claude Code](https://code.claude.com)를 쓴다면 🐾 메뉴 → **Claude Code 연결**을 눌러요. `~/.claude/settings.json`에 냥펫 훅이 추가되고, 원래 파일은 `settings.json.nyangpet-backup`으로 백업돼요.

- 연결 후 Claude Code를 다시 시작하면 반영돼요.
- 승인 말풍선에서 **터미널에서**를 누르거나 100초 동안 답하지 않으면 평소처럼 Claude Code 화면에서 직접 고를 수 있어요.
- 냥펫이 꺼져 있으면 훅은 아무 일도 하지 않아서 Claude Code가 평소처럼 동작해요.
- 냥펫 앱 위치를 옮겼다면 연결을 해제했다가 다시 연결해 주세요.

> 일반 Claude 채팅 앱은 답변 완료나 승인 요청 신호를 외부 앱에 알려주지 않아서, 작업 중·완료·승인 기능은 Claude Code에서만 동작해요.

## 종료 · 삭제

- 종료: 🐾 메뉴 → **냥펫 종료**
- 삭제: Claude Code와 연결했다면 먼저 🐾 메뉴에서 **연결 해제**를 누르고, 종료한 뒤 `NyangPet.app`을 휴지통으로 옮겨요.

## 직접 빌드하기

```bash
git clone https://github.com/dalimoon/nyangpet.git
cd nyangpet
./build.sh            # ~/Applications/NyangPet.app 에 설치
./build.sh --release  # dist/NyangPet.zip 생성
```

코드는 `main.swift` 파일 하나예요. 캐릭터 도트는 `Characters`에 글자 지도로 그려져 있어서, 글자만 바꿔도 새 캐릭터를 만들 수 있어요.

## 참고

Anthropic이 만든 공식 앱이 아닌 개인 팬 프로젝트예요. 캐릭터는 이 프로젝트를 위해 새로 그렸어요.

## 라이선스

[MIT](LICENSE)
