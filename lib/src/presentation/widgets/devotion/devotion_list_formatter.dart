import "package:flutter/services.dart";

/// 메모 앱의 목록처럼: "- "나 "1. "로 시작하는 줄에서 엔터를 치면 다음 줄에 같은 기호(번호는 하나 더)를 붙인다.
/// 기호만 있는 빈 항목에서 엔터를 치면 목록을 끝낸다 (기호를 지우고 줄은 늘리지 않는다).
class DevotionListFormatter extends TextInputFormatter {
  const DevotionListFormatter();

  static final _item = RegExp(r"^(- |(\d+)\. )");

  static final _blankLine = RegExp(r"^\s*(-|\d+\.)?\s*$");

  /// 쓴 글이 없는지: 비었거나 띄어쓰기·엔터·목록 기호뿐이면 true.
  static bool isBlank(String text) =>
      text.split("\n").every(_blankLine.hasMatch);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cursor = oldValue.selection.baseOffset;

    if (!oldValue.selection.isCollapsed || cursor < 0) return newValue;

    final before = oldValue.text.substring(0, cursor);

    final after = oldValue.text.substring(cursor);

    // 커서 자리에 엔터 하나만 들어온 경우만 다룬다 (붙여넣기·지우기·한글 조합 중 변경은 그대로).
    if (newValue.text != "$before\n$after") return newValue;

    final lineStart = before.lastIndexOf("\n") + 1;

    final line = before.substring(lineStart);

    final match = _item.firstMatch(line);

    if (match == null) return newValue;

    // 기호만 있는 빈 항목(커서 뒤에도 같은 줄 글이 없음): 목록을 끝낸다.
    if (line == match[0] && (after.isEmpty || after.startsWith("\n"))) {
      return TextEditingValue(
        text: before.substring(0, lineStart) + after,
        selection: TextSelection.collapsed(offset: lineStart),
      );
    }

    final number = match[2];

    final marker = number == null ? "- " : "${int.parse(number) + 1}. ";

    return TextEditingValue(
      text: "$before\n$marker$after",
      selection: TextSelection.collapsed(offset: cursor + 1 + marker.length),
    );
  }
}
