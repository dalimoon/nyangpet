#!/bin/bash
# 냥펫 빌드 스크립트
#   ./build.sh            → ~/Applications/NyangPet.app 에 설치
#   ./build.sh --release  → dist/NyangPet.zip 생성 (애플 실리콘 + 인텔 겸용)
set -e
cd "$(dirname "$0")"

if [ "$1" = "--release" ]; then
  APP="dist/NyangPet.app"
  rm -rf dist
else
  APP="$HOME/Applications/NyangPet.app"
fi

BUILD="$(mktemp -d)"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -swift-version 5 -target arm64-apple-macos13 main.swift -o "$BUILD/arm64" -framework AppKit
swiftc -O -swift-version 5 -target x86_64-apple-macos13 main.swift -o "$BUILD/x86_64" -framework AppKit
lipo -create "$BUILD/arm64" "$BUILD/x86_64" -output "$APP/Contents/MacOS/NyangPet"

cp Info.plist "$APP/Contents/Info.plist"
cp assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp hook/nyangpet-hook "$APP/Contents/Resources/nyangpet-hook"
chmod +x "$APP/Contents/Resources/nyangpet-hook"
codesign --force -s - "$APP"
rm -rf "$BUILD"

if [ "$1" = "--release" ]; then
  (cd dist && ditto -c -k --keepParent NyangPet.app NyangPet.zip)
  echo "release: dist/NyangPet.zip"
else
  echo "installed: $APP"
fi
