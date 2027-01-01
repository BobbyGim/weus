import "package:flutter/rendering.dart" show OverflowBoxFit;
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// QT·PBS 작성 화면의 단계 표시. 칸마다 선으로 이은 원이 있고, 지금 칸([step], 0부터)의 원 아래에만 이름([labels])을 쓴다.
/// 지난 칸은 체크, 지금 칸은 색을 채운 숫자, 남은 칸은 회색 원의 숫자.
class DevotionStepBar extends StatelessWidget {
  const DevotionStepBar({super.key, required this.step, required this.labels});

  final int step;

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    // 원을 잇는 선 반쪽. 양 끝 바깥쪽(null)은 비워 둔다.
    Widget line(bool? passed) => Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 2,
        color: switch (passed) {
          null => Colors.transparent,
          true => colors.primary,
          false => colors.surfaceContainerHighest,
        },
      ),
    );

    return Semantics(
      label: "${labels.length}단계 중 ${step + 1}단계, ${labels[step]}",
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Column(
                spacing: AppSpacing.xs,
                children: [
                  Row(
                    children: [
                      line(i == 0 ? null : i <= step),

                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= step
                              ? colors.primary
                              : colors.surfaceContainerHighest,
                        ),
                        child: i < step
                            ? Icon(
                                LucideIcons.check,
                                size: 14,
                                color: colors.onPrimary,
                              )
                            : Text(
                                "${i + 1}",
                                // 원 크기가 정해져 있어 숫자는 키우지 않는다.
                                textScaler: TextScaler.noScaling,
                                style: text.labelSmall!.copyWith(
                                  color: i == step
                                      ? colors.onPrimary
                                      : colors.onSurface,
                                ),
                              ),
                      ),

                      line(i == labels.length - 1 ? null : i < step),
                    ],
                  ),

                  // 칸보다 긴 이름은 비어 있는 옆 칸 아래로 넘겨 한 줄로 보인다.
                  if (i == step)
                    OverflowBox(
                      maxWidth: double.infinity,
                      fit: OverflowBoxFit.deferToChild,
                      child: Text(label, style: text.labelMedium),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
