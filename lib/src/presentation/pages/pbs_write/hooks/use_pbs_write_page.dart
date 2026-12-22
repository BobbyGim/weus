import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/hooks/hooks.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";

/// PBS 작성 폼: 본문 → 관찰 → 해석 → 적용을 한 칸씩 차례로 쓴다.
/// [step]은 지금 칸(0부터), [field]는 그 칸의 이름·안내 문구·입력 컨트롤러, [total]은 칸 수.
/// [next]는 다음 칸으로(마지막 칸이면 저장), 본문을 적어야 켜지고 저장하는 동안([sending])은 꺼진다.
/// [prev]는 앞 칸으로(첫 칸이면 null). 저장하면 스낵바를 띄우고 true를 돌려주며 닫는다.
/// 쓰는 동안 10초마다 서버에 자동 저장하고([draftSaving]은 보내는 중, [saveDraft]는 바로 저장),
/// 저장을 누르지 않고 나갔다 다시 열면 이어 쓸지 묻는다 (그래서 나갈 때 묻지 않는다).
({
  int step,
  int total,
  bool last,
  ({String label, String hint, TextEditingController input, VoidCallback? pick})
  field,
  bool sending,
  bool draftSaving,
  VoidCallback saveDraft,
  VoidCallback? next,
  VoidCallback? prev,
})
usePbsWritePage(WidgetRef ref) {
  final context = useContext();

  final passage = useTextEditingController();

  final observation = useTextEditingController();

  final interpretation = useTextEditingController();

  final application = useTextEditingController();

  final inputs = [passage, observation, interpretation, application];

  // 본문 칸은 치지 않고 눌러서 시트에서 고른다.
  final pickPassage = usePassagePicker(passage);

  final step = useState(0);

  final sending = useState(false);

  // clientId를 화면이 열려 있는 동안 유지한다.
  ref.watch(pbsWriteViewModelProvider);

  final viewModel = ref.read(pbsWriteViewModelProvider.notifier);

  final draft = useDevotionDraft(
    label: "PBS",
    inputs: {
      "passage": passage,
      "observation": observation,
      "interpretation": interpretation,
      "application": application,
    },
    read: viewModel.readDraft,
    resume: viewModel.resumeDraft,
    discard: viewModel.discardDraft,
    write: viewModel.autosave,
  );

  // 입력할 때마다 다시 그려서 다음·저장 버튼과 나가기 확인이 입력을 따라간다.
  useListenable(useMemoized(() => Listenable.merge(inputs)));

  final fields = [
    (label: "본문", hint: "본문을 골라 주세요", input: passage, pick: pickPassage),

    (label: "관찰", hint: "본문에 무엇이 쓰여 있나요", input: observation, pick: null),

    (label: "해석", hint: "그 말씀은 무슨 뜻인가요", input: interpretation, pick: null),

    (label: "적용", hint: "내 삶에 어떻게 적용할까요", input: application, pick: null),
  ];

  final last = step.value == fields.length - 1;

  Future<void> save() async {
    sending.value = true;

    try {
      await viewModel.save(draft.fields());

      // 저장했으니 닫으면서 다시 자동 저장하지 않는다.
      draft.stop();

      if (!context.mounted) return;

      showAppSnackBar(context, "PBS를 저장했어요", icon: LucideIcons.circleCheck);

      context.canPop() ? context.pop(true) : context.go("/devotion?tab=pbs");
    } catch (_) {
      if (context.mounted) showAppSnackBar(context, "잠시 후 다시 시도해 주세요");
    } finally {
      if (context.mounted) sending.value = false;
    }
  }

  return (
    step: step.value,
    total: fields.length,
    last: last,
    field: fields[step.value],
    sending: sending.value,
    draftSaving: draft.saving,
    saveDraft: draft.saveNow,
    next: passage.text.trim().isEmpty || sending.value
        ? null
        : last
        ? save
        : () => step.value++,
    prev: step.value == 0 || sending.value ? null : () => step.value--,
  );
}
