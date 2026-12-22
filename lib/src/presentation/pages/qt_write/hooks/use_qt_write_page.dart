import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/hooks/hooks.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";

/// QT 작성 폼: 칸마다 이름·안내 문구·입력 컨트롤러. 본문 칸은 치지 않고 눌러서([pick]) 시트에서 고른다. [save]는 본문을 적어야 켜지고
/// 저장하는 동안([sending])은 꺼진다. 저장하면 스낵바를 띄우고 true를 돌려주며 닫는다.
/// 쓰는 동안 10초마다 서버에 자동 저장하고([draftSaving]은 보내는 중, [saveDraft]는 바로 저장,
/// [keyboardOpen]은 자동 저장 버튼 자리를 정한다),
/// 저장을 누르지 않고 나갔다 다시 열면 이어 쓸지 묻는다 (그래서 나갈 때 묻지 않는다).
({
  List<
    ({
      String label,
      String hint,
      TextEditingController input,
      VoidCallback? pick,
    })
  >
  fields,
  bool sending,
  bool draftSaving,
  bool keyboardOpen,
  VoidCallback saveDraft,
  VoidCallback? save,
})
useQtWritePage(WidgetRef ref) {
  final context = useContext();

  final passage = useTextEditingController();

  final meditation = useTextEditingController();

  final application = useTextEditingController();

  final inputs = [passage, meditation, application];

  final pickPassage = usePassagePicker(passage);

  final sending = useState(false);

  // clientId를 화면이 열려 있는 동안 유지한다.
  ref.watch(qtWriteViewModelProvider);

  final viewModel = ref.read(qtWriteViewModelProvider.notifier);

  final draft = useDevotionDraft(
    label: "QT",
    inputs: {
      "passage": passage,
      "meditation": meditation,
      "application": application,
    },
    read: viewModel.readDraft,
    resume: viewModel.resumeDraft,
    discard: viewModel.discardDraft,
    write: viewModel.autosave,
  );

  // 입력할 때마다 다시 그려서 저장 버튼과 나가기 확인이 입력을 따라간다.
  useListenable(useMemoized(() => Listenable.merge(inputs)));

  Future<void> save() async {
    sending.value = true;

    try {
      await viewModel.save(draft.fields());

      // 저장했으니 닫으면서 다시 자동 저장하지 않는다.
      draft.stop();

      if (!context.mounted) return;

      showAppSnackBar(context, "QT를 저장했어요", icon: LucideIcons.circleCheck);

      context.canPop() ? context.pop(true) : context.go("/devotion");
    } catch (_) {
      if (context.mounted) showAppSnackBar(context, "잠시 후 다시 시도해 주세요");
    } finally {
      if (context.mounted) sending.value = false;
    }
  }

  return (
    sending: sending.value,
    draftSaving: draft.saving,
    keyboardOpen: MediaQuery.viewInsetsOf(context).bottom > 0,
    saveDraft: draft.saveNow,
    fields: [
      (label: "본문", hint: "본문을 골라 주세요", input: passage, pick: pickPassage),

      (
        label: "묵상",
        hint: "말씀을 읽으며 깨달은 점을 적어 주세요",
        input: meditation,
        pick: null,
      ),

      (
        label: "적용",
        hint: "오늘 삶에 적용할 것을 적어 주세요",
        input: application,
        pick: null,
      ),
    ],
    save: passage.text.trim().isEmpty || sending.value ? null : save,
  );
}
