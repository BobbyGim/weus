import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// QT·PBS 작성 화면의 진행 막대. 칸([total])마다 한 토막이고 지금 칸([step], 0부터)까지 채운다.
/// 옆의 "1 / 8" 글자가 같은 내용을 읽어 주어 스크린 리더용 라벨은 없다.
class DevotionStepBar extends StatelessWidget {
  const DevotionStepBar({super.key, required this.step, required this.total});

  final int step;

  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      spacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 4,
              decoration: BoxDecoration(
                color: i <= step
                    ? colors.primary
                    : colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}
