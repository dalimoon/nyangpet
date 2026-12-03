<p align="center">
  <img src="assets/icon_1024.png" width="160" alt="냥펫 아이콘">
</p>

<h1 align="center">냥펫 NyangPet</h1>

<p align="center">맥 화면 아래를 어슬렁거리는 오렌지 도트 고양이.<br>클릭하면 Claude를 열어줘요.</p>

<p align="center">
  <img src="assets/demo.gif" width="360" alt="걸어다니는 냥펫">
</p>

## 하는 일

- Dock 위를 산책하다가 앉아서 눈을 깜빡이고, 가끔 꾸벅꾸벅 졸아요.
- **클릭**하면 하트를 띄우며 폴짝 뛰고 Claude 데스크톱 앱을 열어요. Claude 앱이 없으면 claude.ai가 열려요.
- **드래그**해서 원하는 곳으로 옮길 수 있어요. 놓으면 바닥으로 떨어져요.
- 메뉴 막대의 🐈 아이콘이나 고양이 **우클릭** 메뉴에서 산책, 앉기, 재우기, 쓰다듬기, 종료를 고를 수 있어요.
- Dock에는 아이콘이 생기지 않아요.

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

한 번 열고 나면 다음부터는 그냥 열려요.

### 방법 2. 터미널 한 줄 (경고 없음)

내 맥에서 직접 빌드해서 보안 경고 없이 바로 실행돼요. Xcode 커맨드라인 도구가 필요하고, 없으면 설치 창이 먼저 떠요.

```bash
curl -fsSL https://raw.githubusercontent.com/dalimoon/nyangpet/main/install.sh | bash
```

## 종료 · 삭제

- 종료: 🐈 메뉴 → **냥펫 종료**
- 삭제: 종료한 뒤 응용 프로그램 폴더(또는 `~/Applications`)에서 `NyangPet.app`을 휴지통으로 옮기면 끝이에요.

## 직접 빌드하기

```bash
git clone https://github.com/dalimoon/nyangpet.git
cd nyangpet
./build.sh            # ~/Applications/NyangPet.app 에 설치
./build.sh --release  # dist/NyangPet.zip 생성
```

코드는 `main.swift` 파일 하나예요. 고양이 도트는 파일 위쪽 `Sprites`에 글자 지도로 그려져 있어서, 글자만 바꿔도 모양과 색을 바꿀 수 있어요.

## 참고

Anthropic이 만든 공식 앱이 아닌 개인 팬 프로젝트예요. 고양이 캐릭터는 이 프로젝트를 위해 새로 그렸어요.

## 라이선스

[MIT](LICENSE)
