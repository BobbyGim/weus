import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 절 하나: 왼쪽에 절 번호, 오른쪽에 본문. 번호는 본문과 같은 크기로 첫 줄 글자 바닥선에 맞춘다.
/// 번호는 본문과 같은 색이고, [focused]면 번호는 두고 본문만 옅은 회색 면으로 감싸 강조한다.
/// 번호 칸은 폭을 고정하지 않아 한 자리면 본문이 가깝게, 두 자리면 그만큼 뒤에서 시작한다.
class BibleVerseRow extends StatelessWidget {
  const BibleVerseRow({
    super.key,
    required this.verse,
    required this.text,
    this.focused = false,
    this.onTap,
  });

  final int verse;

  final String text;

  final bool focused;

  /// 번호·본문 어디를 눌러도 불린다. null이면 읽기만 한다 (QT·PBS 읽기).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // 기본 본문 크기(17)에 읽는 글이라 행간만 넓힌다.
    final style = Theme.of(context).textTheme.bodyLarge!
        .copyWith(fontSize: 17, height: 1.75);

    return Semantics(
      container: true,
      button: onTap == null ? null : true,
      selected: onTap == null ? null : focused,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 본문과 같은 글자·줄 높이·위 여백이라 숫자가 첫 줄 글자와 같은 높이에 놓인다.
            // 오른쪽 4에 본문 면의 안쪽 여백 8을 더해 번호와 본문 사이는 12.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.xs,
              ),
              child: Text("$verse", style: style),
            ),

            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                color: focused ? scheme.primaryContainer : scheme.surface,
                child: Text(text, style: style),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
