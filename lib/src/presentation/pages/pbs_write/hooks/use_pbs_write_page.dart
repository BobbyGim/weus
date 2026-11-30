import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

/// PBS 작성 폼: 칸마다 이름·안내 문구·입력 컨트롤러. [save]는 본문을 적어야 켜진다.
({
  List<({String label, String hint, TextEditingController input})> fields,
  VoidCallback? save,
})
usePbsWritePage() {
  final context = useContext();

  final passage = useTextEditingController();

  final observation = useTextEditingController();

  final interpretation = useTextEditingController();

  final application = useTextEditingController();

  // 본문을 입력할 때마다 다시 그려서 저장 버튼이 입력을 따라간다.
  useListenable(passage);

  return (
    fields: [
      (label: "본문", hint: "예: 로마서 8:1-11", input: passage),

      (label: "관찰", hint: "본문에 무엇이 쓰여 있나요", input: observation),

      (label: "해석", hint: "그 말씀은 무슨 뜻인가요", input: interpretation),

      (label: "적용", hint: "내 삶에 어떻게 적용할까요", input: application),
    ],
    // shortcut: 저장할 곳(테이블·repository)이 아직 없어 안내만 띄운다, 저장소를 만들면 VM에서 저장
    save: passage.text.trim().isEmpty
        ? null
        : () => showAppSnackBar(context, "저장 기능은 준비 중이에요"),
  );
}
