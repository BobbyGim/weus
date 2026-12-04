import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";

/// 기도 시간 재기: 지난 시간([time], 1시간 전엔 mm:ss), 원이 찬 정도([progress], 1분에 한 바퀴),
/// 재는 중인지([running]), 시작·일시정지([toggle]), 0으로 되돌리기([reset], 잴 게 없으면 null).
({
  String time,
  double progress,
  bool running,
  VoidCallback toggle,
  VoidCallback? reset,
})
usePrayerPage() {
  final watch = useMemoized(Stopwatch.new);

  final running = useState(false);

  final elapsed = useState(Duration.zero);

  final vsync = useSingleTickerProvider();

  // 재는 동안 매 프레임 갱신해 원이 부드럽게 찬다. 시간은 Stopwatch가 재서 프레임이 밀려도 틀리지 않는다.
  // single ticker provider는 티커를 한 번만 만들 수 있어서, 하나를 만들어 두고 켜고 끈다.
  final ticker = useMemoized(
    () => vsync.createTicker((_) => elapsed.value = watch.elapsed),
  );

  useEffect(() => ticker.dispose, [ticker]);

  useEffect(() {
    running.value ? ticker.start() : ticker.stop();

    return null;
  }, [running.value]);

  final e = elapsed.value;

  String two(int n) => n.toString().padLeft(2, "0");

  final mmss = "${two(e.inMinutes % 60)}:${two(e.inSeconds % 60)}";

  return (
    time: e.inHours > 0 ? "${e.inHours}:$mmss" : mmss,
    progress: e.inMilliseconds % 60000 / 60000,
    running: running.value,
    toggle: () {
      running.value ? watch.stop() : watch.start();

      running.value = !running.value;

      elapsed.value = watch.elapsed;
    },
    reset: !running.value && e == Duration.zero
        ? null
        : () {
            watch
              ..stop()
              ..reset();

            running.value = false;

            elapsed.value = Duration.zero;
          },
  );
}
