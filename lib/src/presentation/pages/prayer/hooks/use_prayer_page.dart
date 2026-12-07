import "dart:async";

import "package:audio_session/audio_session.dart";
import "package:flutter/services.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:just_audio/just_audio.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/utils/utils.dart";

import "../view_models/view_models.dart";

/// 기도 시간 재기: 지난 시간([time], 1시간 전엔 mm:ss), 원이 찬 정도([progress], 1분에 한 바퀴),
/// 재는 중인지([running]), 시작·일시정지([toggle]), 0으로 되돌리기([reset], 재는 중이거나 잴 게 없으면 null).
/// 시작·일시정지·리셋할 때, 재는 동안 15초마다, 앱이 백그라운드로 갈 때 서버에 저장한다.
/// 그래서 멈추지 않고 앱을 꺼도 마지막으로 저장한 시간이 남는다.
/// 재는 동안 `assets/audio/`의 곡을 이름순으로 반복 재생한다(화면이 꺼져도 계속). 곡이 없으면 음악 없이 잰다.
({
  String time,
  double progress,
  bool running,
  VoidCallback toggle,
  VoidCallback? reset,
})
usePrayerPage(WidgetRef ref) {
  final watch = useMemoized(Stopwatch.new);

  final running = useState(false);

  final elapsed = useState(Duration.zero);

  // 기도 한 번(리셋 전까지)의 id. 서버는 이 id로 같은 기록을 덮어쓴다.
  final sessionId = useRef(newUuid());

  final vm = ref.read(prayerViewModelProvider.notifier);

  void save() => vm.save(sessionId.value, watch.elapsed);

  final vsync = useSingleTickerProvider();

  // 재는 동안 매 프레임 갱신해 원이 부드럽게 찬다. 시간은 Stopwatch가 재서 프레임이 밀려도 틀리지 않는다.
  // single ticker provider는 티커를 한 번만 만들 수 있어서, 하나를 만들어 두고 켜고 끈다.
  final ticker = useMemoized(
    () => vsync.createTicker((_) => elapsed.value = watch.elapsed),
  );

  useEffect(() => ticker.dispose, [ticker]);

  // 화면을 닫으면 dispose되어 음악도 멈춘다.
  final player = useMemoized(AudioPlayer.new);

  useEffect(() => player.dispose, [player]);

  // 처음 한 번 곡 목록을 올린다. 다 올리기 전에 시작을 눌러도 올라가는 대로 재생된다.
  useEffect(() {
    Future<void> load() async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);

      final songs =
          manifest
              .listAssets()
              .where(
                (p) => p.startsWith("assets/audio/") && !p.endsWith(".gitkeep"),
              )
              .toList()
            ..sort();

      if (songs.isEmpty) return;

      // 무음 스위치·화면 잠금에도 소리가 나도록 음악 재생용 세션으로 둔다.
      final session = await AudioSession.instance;

      await session.configure(const AudioSessionConfiguration.music());

      await player.setLoopMode(LoopMode.all);

      await player.setAudioSources([
        for (final s in songs) AudioSource.asset(s),
      ]);
    }

    // 다 올리기 전에 화면을 닫으면 dispose된 player에서 실패한다. 음악만 빠지면 되므로 무시한다.
    load().catchError((_) {});

    return null;
  }, const []);

  useEffect(() {
    running.value ? player.play() : player.pause();

    running.value ? ticker.start() : ticker.stop();

    if (!running.value) return null;

    final timer = Timer.periodic(const Duration(seconds: 15), (_) => save());

    return timer.cancel;
  }, [running.value]);

  // 앱 전환 화면으로 가면(곧 꺼질 수 있음) 바로 저장한다.
  useOnAppLifecycleStateChange((_, state) {
    if (watch.isRunning && state != AppLifecycleState.resumed) save();
  });

  // 재는 중에 화면을 닫아도 저장한다.
  useEffect(
    () => () {
      if (watch.isRunning) save();
    },
    const [],
  );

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

      save();
    },
    // 재는 중에는 꺼 둔다: 시작·일시정지 바로 옆이라 손가락이 빗나가 기도 시간이 0이 되지 않게.
    reset: running.value || e == Duration.zero
        ? null
        : () {
            watch.stop();

            save();

            watch.reset();

            // 다음 기도는 첫 곡 처음부터.
            if (player.sequence.isNotEmpty) {
              player.seek(Duration.zero, index: 0);
            }

            sessionId.value = newUuid();

            running.value = false;

            elapsed.value = Duration.zero;
          },
  );
}
