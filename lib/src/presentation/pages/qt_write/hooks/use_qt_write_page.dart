import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

/// QT 작성 폼: 칸마다 이름·안내 문구·입력 컨트롤러. [save]는 본문을 적어야 켜진다.
/// [dirty]는 한 칸이라도 적었는지 (나가기 전에 묻는다).
({
  List<({String label, String hint, TextEditingController input})> fields,
  VoidCallback? save,
  bool dirty,
})
useQtWritePage() {
  final context = useContext();

  final passage = useTextEditingController();

  final meditation = useTextEditingController();

  final application = useTextEditingController();

  final inputs = [passage, meditation, application];

  // 입력할 때마다 다시 그려서 저장 버튼과 나가기 확인이 입력을 따라간다.
  useListenable(useMemoized(() => Listenable.merge(inputs)));

  return (
    dirty: inputs.any((c) => c.text.trim().isNotEmpty),
    fields: [
      (label: "본문", hint: "예: 요한복음 3:16", input: passage),

      (label: "묵상", hint: "말씀을 읽으며 깨달은 점을 적어 주세요", input: meditation),

      (label: "적용", hint: "오늘 삶에 적용할 것을 적어 주세요", input: application),
    ],
    // shortcut: 저장할 곳(테이블·repository)이 아직 없어 안내만 띄운다, 저장소를 만들면 VM에서 저장
    save: passage.text.trim().isEmpty
        ? null
        : () => showAppSnackBar(context, "저장 기능은 준비 중이에요"),
  );
}
