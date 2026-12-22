import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

/// QT·PBS 본문 칸을 누르면 본문 고르기 시트를 띄우고, 고른 본문("요한복음 3:16-18")을
/// [passage]에 넣는다. 고르지 않고 닫으면 그대로 둔다.
VoidCallback usePassagePicker(TextEditingController passage) {
  final context = useContext();

  return () async {
    // 키보드가 떠 있으면 내린다.
    FocusScope.of(context).unfocus();

    final picked = await showBiblePassageSheet(context);

    if (picked != null) passage.text = picked;
  };
}
