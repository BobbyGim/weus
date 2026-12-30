import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 장 또는 절 번호 칸 5열. [selected] 번호는 칸 안의 검정 원으로 표시한다.
class BibleNumberGrid extends StatelessWidget {
  const BibleNumberGrid({
    super.key,
    required this.count,
    required this.unit,
    required this.selected,
    required this.onTap,
  });

  final int count;

  /// 스크린 리더용 단위 ("장", "절").
  final String unit;

  final Set<int> selected;

  final void Function(int n) onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisExtent: 48,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
      ),
      itemCount: count,
      itemBuilder: (_, i) {
        final on = selected.contains(i + 1);

        // 버튼 모양(회색 칸) 없이 숫자만. 누르면 숫자 둘레 원으로 반응한다.
        return Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => onTap(i + 1),
            customBorder: const CircleBorder(),
            child: Center(
              // 고른 번호는 칸 안의 검정 원에 흰 글씨.
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: on
                    ? BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      )
                    : null,
                child: Text(
                  "${i + 1}",
                  style: text.bodyLarge!.copyWith(
                    color: on ? scheme.onPrimary : null,
                    fontWeight: on ? FontWeight.w700 : null,
                  ),
                  semanticsLabel: on ? "${i + 1}$unit, 선택됨" : "${i + 1}$unit",
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
