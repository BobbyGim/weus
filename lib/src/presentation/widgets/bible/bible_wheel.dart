import "package:cupertino_ui/cupertino_ui.dart";
import "package:material_ui/material_ui.dart";

/// 위아래로 굴려 고르는 휠 하나 (iOS 피커처럼 가운데 칸이 고른 것, 위아래는 흐리게).
/// 칸을 누르면 [onTap]에 그 번호를 넘긴다.
class BibleWheel extends StatelessWidget {
  const BibleWheel({
    super.key,
    required this.items,
    required this.controller,
    required this.onChanged,
    required this.onTap,
  });

  final List<String> items;

  final FixedExtentScrollController controller;

  final void Function(int index) onChanged;

  final void Function(int index) onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return CupertinoPicker(
      scrollController: controller,
      itemExtent: 44,
      // 칸을 겹치지 않고(squeeze 1) 덜 휘게 해서, 가운데 위아래로 반 칸씩만 보이게 한다.
      squeeze: 1,
      diameterRatio: 2,
      magnification: 1.1,
      useMagnifier: true,
      onSelectedItemChanged: onChanged,
      children: [
        for (final (i, item) in items.indexed)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(i),
            child: Center(
              child: Text(
                item,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium,
              ),
            ),
          ),
      ],
    );
  }
}
