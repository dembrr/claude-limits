# ClaudeLimits

Мини-апка для строки меню macOS: показывает, сколько израсходовано лимитов Claude, в виде `[✳ 5ч | неделя]` в процентах.

- Обновляется раз в минуту, в меню только «Выход» (⌘Q).
- Один файл на Swift, без зависимостей.

## Как работает

Берёт OAuth-токен Claude Code из Keychain (`Claude Code-credentials`) и запрашивает
`https://api.anthropic.com/api/oauth/usage`. Это тот же источник, из которого `/usage` в Claude Code берёт проценты.
Эндпоинт **недокументированный** и может измениться. При ошибке показывается `? | ?`.

## Требования

- macOS, Xcode Command Line Tools (`swiftc`)
- Claude Code, в котором выполнен вход
- Claude.app (необязательно): из него при сборке копируется значок, в репозиторий он не входит.
  Без Claude.app будет нарисован запасной значок.

## Установка

```sh
./install.sh   # сборка + /Applications + автозапуск (LaunchAgent)
```

Только собрать: `./build.sh`.

Убрать из автозапуска:

```sh
launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/local.claude-limits.plist
rm ~/Library/LaunchAgents/local.claude-limits.plist
```
