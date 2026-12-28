import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// QT·PBS 작성 화면의 헤더 제목. 고른 본문을 보이고, 누르면 다시 고른다.
class DevotionPassageTitle extends StatelessWidget {
  const DevotionPassageTitle({
    super.key,
    required this.passage,
    required this.onPick,
  });

  final String passage;

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      hint: "본문 다시 고르기",
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Center(
            // 글자 너비만 차지해야 헤더 한가운데에 놓인다.
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              passage.isEmpty ? "본문을 골라 주세요" : passage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
