import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 본문 아래 고정 줄: 왼쪽 이전 장, 오른쪽 다음 장 (회색 원 화살표 버튼). 없는 쪽은 비운다.
/// 장 이름([prevLabel], [nextLabel])은 화면에 쓰지 않고 길게 누를 때·스크린 리더에만 알린다.
/// [onPrev]·[onNext]가 null이면(불러오는 중) 버튼은 흐리게 보이고 눌리지 않는다.
class BibleChapterNav extends StatelessWidget {
  const BibleChapterNav({
    super.key,
    required this.prevLabel,
    required this.nextLabel,
    required this.onPrev,
    required this.onNext,
  });

  final String? prevLabel;

  final String? nextLabel;

  final VoidCallback? onPrev;

  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget button(String label, IconData icon, VoidCallback? onTap) =>
        IconButton(
          onPressed: onTap,
          tooltip: label.trim(),
          style: IconButton.styleFrom(
            backgroundColor: scheme.surfaceContainer,
            disabledBackgroundColor: scheme.surfaceContainer,
            foregroundColor: scheme.onSurface,
            minimumSize: const Size(44, 44),
          ),
          icon: Icon(icon, size: 20),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              if (prevLabel case final label?)
                button("이전 장 $label", LucideIcons.chevronLeft, onPrev),

              const Spacer(),

              if (nextLabel case final label?)
                button("다음 장 $label", LucideIcons.chevronRight, onNext),
            ],
          ),
        ),
      ),
    );
  }
}
