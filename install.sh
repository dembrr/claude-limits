#!/bin/zsh
# Собирает, ставит в /Applications и добавляет в автозапуск (LaunchAgent).
set -e
cd "$(dirname "$0")"
./build.sh
pkill -x ClaudeLimits 2>/dev/null || true
rm -rf /Applications/ClaudeLimits.app
cp -R ClaudeLimits.app /Applications/
PLIST=~/Library/LaunchAgents/local.claude-limits.plist
cat > $PLIST <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>local.claude-limits</string>
<key>ProgramArguments</key><array><string>/usr/bin/open</string><string>-a</string><string>/Applications/ClaudeLimits.app</string></array>
<key>RunAtLoad</key><true/>
</dict></plist>
P
launchctl bootout gui/$(id -u) $PLIST 2>/dev/null || true
launchctl bootstrap gui/$(id -u) $PLIST
echo "Установлено и добавлено в автозапуск"
