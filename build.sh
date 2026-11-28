#!/bin/zsh
# Сборка ClaudeLimits.app. Значок берётся из установленного Claude.app (в репозиторий не кладём — это логотип Anthropic).
set -e
cd "$(dirname "$0")"
APP=ClaudeLimits.app
rm -rf $APP
mkdir -p $APP/Contents/MacOS $APP/Contents/Resources
swiftc -O main.swift -o $APP/Contents/MacOS/ClaudeLimits
cp Info.plist $APP/Contents/Info.plist
SRC=/Applications/Claude.app/Contents/Resources
if [ -f "$SRC/TrayIconTemplate.png" ]; then
  cp "$SRC"/TrayIconTemplate*.png $APP/Contents/Resources/
else
  echo "Claude.app не найден — будет запасной значок"
fi
codesign -s - --force $APP
echo "Собрано: $APP"
