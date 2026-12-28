import "package:material_ui/material_ui.dart";

/// 기도 시간 원: 가운데 지난 시간([time]), 1분마다 한 바퀴 차는 원([progress]). 눌러도 시작·일시정지([onTap]).
/// 읽기 프로그램이 매 초 읽지 않게 숫자는 빼고 버튼으로만 알린다.
class PrayerDial extends StatelessWidget {
  const PrayerDial({
    super.key,
    required this.time,
    required this.progress,
    required this.running,
    required this.onTap,
  });

  final String time;

  final double progress;

  final bool running;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: running ? "일시정지" : "시작",
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    color: scheme.primary,
                    backgroundColor: scheme.primaryContainer,
                  ),
                ),

                Text(
                  time,
                  style: text.displayLarge!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: running ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
