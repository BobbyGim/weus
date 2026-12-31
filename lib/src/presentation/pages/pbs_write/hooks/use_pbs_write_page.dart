import "package:cupertino_ui/cupertino_ui.dart"
    show
        CupertinoActionSheet,
        CupertinoActionSheetAction,
        CupertinoColors,
        CupertinoDynamicColor,
        showCupertinoModalPopup;
import "package:flutter/services.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/hooks/hooks.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";

// PBS 칸마다의 안내 문구: 무엇을 하는 칸인지, 무엇을 적는지, 예시 (칸 순서와 이름은 DevotionType.pbs.sections).
const _hints = {
  "paragraphs":
      "본문을 내용이 바뀌는 곳에서 나누는 칸이에요.\n"
      "문단마다 절 범위와 짧은 제목을 적어 보세요.\n\n"
      "예) 1-5절 뱀의 유혹",

  "summary":
      "본문 전체의 핵심을 한 문장으로 줄이는 칸이에요.\n"
      "나눈 문단의 제목을 이어 보면 쉬워요.\n\n"
      "예) 사람은 죄를 짓고 숨었지만 하나님이 찾아오셨다",

  "belief":
      "본문이 알려 주는 믿어야 할 진리를 찾는 칸이에요.\n"
      "하나님이 어떤 분이신지, 어떤 약속을 하셨는지 적어 보세요.\n\n"
      "예) 하나님은 죄인을 먼저 찾아오시는 분이다",

  "praise":
      "본문을 읽고 하나님께 감사하고 찬양하는 칸이에요.\n"
      "하나님의 성품이나 하신 일 가운데 감사한 것을 적어 보세요.\n\n"
      "예) 나를 포기하지 않으시니 감사합니다",

  "repentance":
      "말씀에 비추어 나를 돌아보는 칸이에요.\n"
      "하나님 앞에서 잘못한 것, 돌이켜야 할 것을 솔직하게 적어 보세요.\n\n"
      "예) 잘못을 남의 탓으로 돌린 것을 회개합니다",

  "petition":
      "말씀대로 살도록 하나님께 도움을 구하는 칸이에요.\n"
      "나와 이웃을 위해 구할 것을 적어 보세요.\n\n"
      "예) 유혹 앞에서 말씀을 기억하게 해 주세요",

  "action":
      "말씀에 순종해 바로 실천할 일을 정하는 칸이에요.\n"
      "언제, 무엇을 할지 오늘 할 수 있는 일로 적어 보세요.\n\n"
      "예) 오늘 저녁에 친구에게 먼저 사과하기",
};

/// PBS 작성·수정 폼: 새로 쓰면 열자마자 본문 고르기 시트를 띄우고(고르지 않고 닫으면 화면도 닫는다), 읽기 → 문단 나누기 → 한 줄 요약 → 믿어야 할 것 →
/// 감사 찬양 → 회개 → 간구 → 즉시 취해야 할 것을 한 칸씩 차례로 한다. 읽기([step] 0, [field]는 null)는 본문의 장들([chapters],
/// 소제목 포함, 받는 중이면 [chaptersLoading])을 보여 주기만 하고 따로 저장하지 않는다. [id]가 있으면 그 글을 받아 채우고 고친다([editing]).
/// [passage]는 고른 본문, [pickPassage]는 금주 PBS 본문과 성경 선택 중 골라 본문을 정한다(바꿀 때는 묻고, 바꾸면 비우고 처음부터). [step]은 지금 칸(0부터), [label]은 그 칸 이름,
/// [field]는 글 칸의 안내 문구·입력 컨트롤러, [total]은 칸 수.
/// [next]는 다음 칸으로(마지막 칸이면 저장), 본문이 있고 글 칸이면 글을 써야 켜지고 저장하는 동안([sending])은 꺼진다.
/// [prev]는 앞 칸으로(첫 칸이면 null). 저장하면 [done]이 되어 완료 화면을 보이고, [close]로 true를 돌려주며 닫는다.
/// 쓰는 동안 10초마다 서버에 자동 저장하고([draftSaving]은 보내는 중, [saveDraft]는 바로 저장),
/// 새로 쓰다가 저장을 누르지 않고 나갔다 다시 열면 이어 쓸지 묻는다 (그래서 나갈 때 묻지 않는다).
/// 고칠 글을 받는 동안은 [loading].
({
  bool editing,
  bool loading,
  int step,
  int total,
  bool last,
  String label,
  ({String hint, TextEditingController input})? field,
  List<BibleChapter>? chapters,
  bool chaptersLoading,
  bool done,
  String passage,
  VoidCallback pickPassage,
  VoidCallback close,
  bool sending,
  bool draftSaving,
  VoidCallback saveDraft,
  VoidCallback? next,
  VoidCallback? prev,
})
usePbsWritePage(WidgetRef ref, {int? id}) {
  final context = useContext();

  final passage = useTextEditingController();

  // 칸 수가 정해져 있어 훅을 부르는 순서가 늘 같다.
  final sections = {
    for (final s in DevotionType.pbs.sections)
      s.key: useTextEditingController(),
  };

  final inputs = {"passage": passage, ...sections};

  // 본문 칸은 치지 않고 눌러서 시트에서 고른다.
  final picker = usePassagePicker(
    passage,
    message: "지금까지 쓴 내용은 모두 지워지고 처음부터 시작해요.",
  );

  final step = useState(0);

  final sending = useState(false);

  final done = useState(false);

  // 고칠 글은 받기 전에 쓰기 시작하면 받은 글로 채우지 못하니, 받는 동안 막아 둔다.
  final loading = useState(id != null);

  // clientId를 화면이 열려 있는 동안 유지한다.
  ref.watch(pbsWriteViewModelProvider);

  final viewModel = ref.read(pbsWriteViewModelProvider.notifier);

  void close() => context.canPop()
      ? context.pop(true)
      : context.go(id == null ? "/devotion?tab=pbs" : "/devotion/$id");

  Future<Map<String, String>?> load(int id) async {
    final post = await viewModel.edit(id);

    if (!context.mounted) return null;

    loading.value = false;

    if (post == null) {
      showAppSnackBar(context, "PBS를 불러오지 못했어요");

      close();
    }

    return post;
  }

  // 금주 PBS 본문을 받아 넣는다. 정해진 본문이 없거나 받지 못하면 알리고 성경에서 고르게 한다.
  // 쓰던 본문을 바꿨으면 true.
  Future<bool> fillWeekPassage() async {
    loading.value = true;

    String? week;

    try {
      week = await viewModel.weekPassage();
    } catch (_) {}

    if (!context.mounted) return false;

    loading.value = false;

    if (week != null) return picker.change(week);

    showAppSnackBar(context, "금주 PBS 본문을 가져오지 못했어요. 성경에서 골라 주세요");

    return picker.pick();
  }

  // 본문을 어떻게 정할지 묻는다: 성경 선택 / 금주 PBS 하기. 닫으면 그대로 둔다.
  // 쓰던 본문을 바꾸면 본문만 남기고 모두 비운 뒤 처음(읽기)부터 다시 한다.
  Future<void> pickPassage() async {
    FocusScope.of(context).unfocus();

    final week = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text("어떤 본문으로 쓸까요?"),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("성경 선택"),
          ),

          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("금주 PBS 하기"),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            "닫기",
            style: TextStyle(
              color: CupertinoDynamicColor.resolve(
                CupertinoColors.systemRed,
                context,
              ),
            ),
          ),
        ),
      ),
    );

    if (week == null || !context.mounted) return;

    final changed = await (week ? fillWeekPassage() : picker.pick());

    if (!changed) return;

    step.value = 0;

    for (final s in sections.values) {
      s.clear();
    }
  }

  // 새로 쓸 때: 쓰던 글을 이어 쓰면 마지막으로 쓴 칸부터 보여 주고, 본문이 비어 있으면 바로 고르게 한다
  // (고르지 않으면 닫는다).
  Future<void> pickFirst() async {
    if (passage.text.trim().isNotEmpty) {
      final written = DevotionType.pbs.sections.lastIndexWhere(
        (s) => sections[s.key]!.text.trim().isNotEmpty,
      );

      // 칸 순서는 읽기(0) 다음부터라 하나 더한다. 쓴 칸이 없으면 읽기부터.
      step.value = written < 0 ? 0 : written + 1;

      return;
    }

    await pickPassage();

    if (context.mounted && passage.text.trim().isEmpty) close();
  }

  final draft = useDevotionDraft(
    label: "PBS",
    inputs: inputs,
    read: id == null ? viewModel.readDraft : () => load(id),
    resume: id == null ? viewModel.resumeDraft : () {},
    discard: id == null ? viewModel.discardDraft : () async {},
    write: viewModel.autosave,
    confirm: id == null,
    onReady: id == null ? pickFirst : null,
  );

  // 입력할 때마다 다시 그려서 다음·저장 버튼과 나가기 확인이 입력을 따라간다.
  useListenable(useMemoized(() => Listenable.merge(inputs.values)));

  // 읽기 다음에 글 칸들.
  final total = DevotionType.pbs.sections.length + 1;

  final section = step.value == 0
      ? null
      : DevotionType.pbs.sections[step.value - 1];

  final blank =
      section != null &&
      DevotionListFormatter.isBlank(sections[section.key]!.text);

  // 읽기에서 보여 줄 본문 (소제목 포함). 본문이 바뀔 때만 다시 받는다.
  final reading = usePassageReading(ref, passage.text.trim());

  final last = step.value == total - 1;

  Future<void> save() async {
    sending.value = true;

    try {
      await viewModel.save(draft.fields());

      // 저장했으니 닫으면서 다시 자동 저장하지 않는다.
      draft.stop();

      if (!context.mounted) return;

      // 닫지 않고 작성 화면 자리에 완료 화면을 띄운다. 확인을 누르면 닫는다([close]).
      HapticFeedback.mediumImpact();

      done.value = true;
    } catch (_) {
      if (context.mounted) showAppSnackBar(context, "잠시 후 다시 시도해 주세요");
    } finally {
      if (context.mounted) sending.value = false;
    }
  }

  return (
    editing: id != null,
    loading: loading.value,
    done: done.value,
    passage: passage.text.trim(),
    pickPassage: pickPassage,
    close: close,
    step: step.value,
    total: total,
    last: last,
    label: section?.label ?? "읽기",
    field: section == null
        ? null
        : (hint: _hints[section.key]!, input: sections[section.key]!),
    chapters: reading.data,
    chaptersLoading: reading.connectionState != ConnectionState.done,
    sending: sending.value,
    draftSaving: draft.saving,
    saveDraft: draft.saveNow,
    next: passage.text.trim().isEmpty || blank || sending.value
        ? null
        : last
        ? save
        : () => step.value++,
    prev: step.value == 0 || sending.value ? null : () => step.value--,
  );
}
