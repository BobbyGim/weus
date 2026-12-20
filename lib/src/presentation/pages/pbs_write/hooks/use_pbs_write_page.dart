import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

/// PBS 작성 폼: 본문 → 관찰 → 해석 → 적용을 한 칸씩 차례로 쓴다.
/// [step]은 지금 칸(0부터), [field]는 그 칸의 이름·안내 문구·입력 컨트롤러, [total]은 칸 수.
/// [next]는 다음 칸으로(마지막 칸이면 저장), 본문을 적어야 켜진다. [prev]는 앞 칸으로(첫 칸이면 null).
/// [dirty]는 한 칸이라도 적었는지 (나가기 전에 묻는다).
({
  int step,
  int total,
  bool last,
  ({String label, String hint, TextEditingController input}) field,
  VoidCallback? next,
  VoidCallback? prev,
  bool dirty,
})
usePbsWritePage() {
  final context = useContext();

  final passage = useTextEditingController();

  final observation = useTextEditingController();

  final interpretation = useTextEditingController();

  final application = useTextEditingController();

  final inputs = [passage, observation, interpretation, application];

  final step = useState(0);

  // 입력할 때마다 다시 그려서 다음·저장 버튼과 나가기 확인이 입력을 따라간다.
  useListenable(useMemoized(() => Listenable.merge(inputs)));

  final fields = [
    (label: "본문", hint: "예: 로마서 8:1-11", input: passage),

    (label: "관찰", hint: "본문에 무엇이 쓰여 있나요", input: observation),

    (label: "해석", hint: "그 말씀은 무슨 뜻인가요", input: interpretation),

    (label: "적용", hint: "내 삶에 어떻게 적용할까요", input: application),
  ];

  final last = step.value == fields.length - 1;

  return (
    step: step.value,
    total: fields.length,
    last: last,
    field: fields[step.value],
    dirty: inputs.any((c) => c.text.trim().isNotEmpty),
    next: passage.text.trim().isEmpty
        ? null
        : last
        // shortcut: 저장할 곳(테이블·repository)이 아직 없어 안내만 띄운다, 저장소를 만들면 VM에서 저장
        ? () => showAppSnackBar(context, "저장 기능은 준비 중이에요")
        : () => step.value++,
    prev: step.value == 0 ? null : () => step.value--,
  );
}
