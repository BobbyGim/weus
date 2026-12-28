import "package:material_ui/material_ui.dart";

import "devotion_list_formatter.dart";

/// QT·PBS의 글 칸. 메모 앱처럼 면·테두리 없이 남는 높이를 채우고, 비어 있으면 [hint](칸마다의 안내 문구)를 보인다.
class DevotionField extends StatelessWidget {
  const DevotionField({super.key, required this.input, required this.hint});

  final TextEditingController input;

  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: input,
      expands: true,
      maxLines: null,
      textAlignVertical: TextAlignVertical.top,
      textInputAction: TextInputAction.newline,
      style: Theme.of(context).textTheme.bodyLarge,
      // "- "·"1. " 줄에서 엔터를 치면 다음 줄에 목록 기호를 이어 붙인다.
      inputFormatters: const [DevotionListFormatter()],
      // 테마의 포커스 테두리가 덮어쓰지 않게 테두리 셋을 모두 없앤다.
      decoration: InputDecoration.collapsed(hintText: hint).copyWith(
        // 안내 문구가 여러 줄이라 줄이지 않고 다 보인다.
        hintMaxLines: 10,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    );
  }
}
