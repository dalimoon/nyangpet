#!/bin/bash
# 냥펫 한 줄 설치: 내 맥에서 직접 빌드하므로 보안 경고 없이 실행돼요.
#   curl -fsSL https://raw.githubusercontent.com/dalimoon/nyangpet/main/install.sh | bash
set -e

if ! xcrun --find swiftc >/dev/null 2>&1; then
  echo "Xcode 커맨드라인 도구가 필요해요. 설치 창이 뜨면 '설치'를 누르고, 끝나면 이 명령을 다시 실행해 주세요."
  xcode-select --install || true
  exit 1
fi

TMP="$(mktemp -d)"
curl -fsSL https://github.com/dalimoon/nyangpet/archive/refs/heads/main.tar.gz | tar -xz -C "$TMP"
pkill -x NyangPet 2>/dev/null || true
bash "$TMP/nyangpet-main/build.sh"
rm -rf "$TMP"
open "$HOME/Applications/NyangPet.app"
echo "냥펫이 화면에 나타났어요! 메뉴 막대의 🐈 아이콘에서 종료할 수 있어요."
