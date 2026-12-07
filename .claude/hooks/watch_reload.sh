#!/bin/bash
# lib/ 아래 .dart가 저장되면 실행 중인 `flutter run`에 hot reload(SIGUSR1)를 보낸다.
# 에디터에서 직접 고친 것도 반영되게 터미널 탭 하나에 띄워 둔다. Ctrl-C로 끈다.
cd "$(dirname "$0")/../.." || exit 1

stamp=$(mktemp)

echo "lib/ 저장을 지켜보는 중 (Ctrl-C로 종료)"

while sleep 1; do
  changed=$(find lib -name "*.dart" ! -name "*.g.dart" ! -name "*.freezed.dart" -newer "$stamp" -print -quit)

  [ -z "$changed" ] && continue

  touch "$stamp"

  pkill -USR1 -f "flutter_tools.snapshot run" && echo "$(date +%H:%M:%S) hot reload: $changed"
done
