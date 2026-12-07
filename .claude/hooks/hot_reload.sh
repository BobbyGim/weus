#!/bin/bash
# PostToolUse(Edit|Write): lib/ 아래 .dart를 고치면 실행 중인 `flutter run`에 hot reload를 보낸다.
# flutter run은 SIGUSR1을 받으면 hot reload(키보드 r과 같음)를 한다. 실행 중이 아니면 아무것도 안 한다.
input=$(cat)
f=$(jq -r '.tool_input.file_path // empty' <<<"$input")

case "$f" in
  *.g.dart | *.freezed.dart | *.config.dart | *.gen.dart) exit 0 ;;
  "$CLAUDE_PROJECT_DIR"/lib/*.dart) ;;
  *) exit 0 ;;
esac

pkill -USR1 -f "flutter_tools.snapshot run" 2>/dev/null

exit 0
