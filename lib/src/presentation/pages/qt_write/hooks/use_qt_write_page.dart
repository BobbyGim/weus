import "package:flutter/services.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/hooks/hooks.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";

// QT 칸마다의 안내 문구: 무엇을 하는 칸인지, 무엇을 적는지, 예시 (칸 순서와 이름은 DevotionType.qt.sections).
const _hints = {
  "observation":
      "본문에 무엇이 쓰여 있는지 살펴보는 칸이에요.\n"
      "누가, 언제, 어디서, 무엇을 했는지와 반복되는 단어를 적어 보세요.\n\n"
      "예) 하나님이 아담을 먼저 찾아와 부르셨다",

  "meditation":
      "관찰한 말씀이 나에게 어떤 뜻인지 생각하는 칸이에요.\n"
      "하나님은 어떤 분이신지, 나에게 무엇을 말씀하시는지 적어 보세요.\n\n"
      "예) 숨어 있는 나를 하나님이 먼저 찾으신다",

  "application":
      "깨달은 말씀을 오늘 삶으로 옮기는 칸이에요.\n"
      "언제, 무엇을 할지 오늘 할 수 있는 일로 적어 보세요.\n\n"
      "예) 자기 전에 10분 동안 솔직하게 기도하기",
};

/// QT 작성·수정 폼: 새로 쓰면 열자마자 성경 본문 고르기 시트를 띄우고(고르지 않고 닫으면 화면도 닫는다),
/// 기도 → 읽기 → 관찰 → 묵상 → 적용을 한 칸씩 차례로 한다. [id]가 있으면 그 글을 받아 채우고 고친다([editing]).
/// 기도 칸([step] 0, [field]는 null)은 기도 페이지처럼 시간을 재며 음악을 틀고([prayer]), 다음을 누르면 멈추고 넘어간다.
/// 읽기([step] 1)는 고른 본문의 장들([chapters], 소제목 포함, 받는 중이면 [chaptersLoading])을 보여 주기만 하고 따로 저장하지 않는다.
/// 기도 시간은 이 글의 기도 시간(prayerSeconds)으로 칸들과 함께 저장되고, 이어 쓰거나 고칠 때는 그 시간부터 이어서 잰다.
/// [passage]는 고른 본문, [pickPassage]는 본문을 다시 고른다(바꿀지 묻고, 바꾸면 기도 시간만 남기고 비운 뒤 읽기부터). [field]는 글 칸(관찰부터, 기도·읽기면 null)의 이름·안내 문구·입력 컨트롤러, [total]은 칸 수.
/// [next]는 다음 칸으로(기도를 시작하기 전이면 기도 시작, 마지막 칸이면 저장, 이름은 [nextLabel], 다음 칸으로 갈 때는 null), 본문이 있고 글 칸이면 글을 써야 켜지고
/// 저장하는 동안([sending])은 꺼진다. [prev]는 앞 칸으로(첫 칸이면 null).
/// 저장하면 [done]이 되어 완료 화면을 보이고, [close]로 true를 돌려주며 닫는다.
/// 쓰는 동안 10초마다 서버에 자동 저장하고([draftSaving]은 보내는 중, [saveDraft]는 바로 저장),
/// 새로 쓰다가 저장을 누르지 않고 나갔다 다시 열면 이어 쓸지 묻는다 (그래서 나갈 때 묻지 않는다).
/// 고칠 글을 받는 동안은 [loading].
({
  bool editing,
  bool loading,
  int step,
  int total,
  String label,
  ({String hint, TextEditingController input})? field,
  List<BibleChapter>? chapters,
  bool chaptersLoading,
  ({String time, double progress, bool running, VoidCallback toggle}) prayer,
  bool done,
  String passage,
  VoidCallback pickPassage,
  VoidCallback close,
  bool sending,
  bool draftSaving,
  VoidCallback saveDraft,
  String? nextLabel,
  VoidCallback? next,
  VoidCallback? prev,
})
useQtWritePage(WidgetRef ref, {int? id}) {
  final context = useContext();

  final passage = useTextEditingController();

  // 칸 수가 정해져 있어 훅을 부르는 순서가 늘 같다.
  final sections = {
    for (final s in DevotionType.qt.sections) s.key: useTextEditingController(),
  };

  // 기도한 초. 칸들과 같이 두어 자동 저장·쓰던 글·고칠 글 불러오기를 그대로 탄다 (화면엔 보이지 않는다).
  final prayerSeconds = useTextEditingController();

  final inputs = {
    "passage": passage,
    "prayerSeconds": prayerSeconds,
    ...sections,
  };

  // QT는 금주 본문이 없어 바로 성경에서 고른다.
  final picker = usePassagePicker(
    passage,
    message: "기도 시간만 남고 지금까지 쓴 내용은 모두 지워져요.",
  );

  final step = useState(0);

  final sending = useState(false);

  final done = useState(false);

  // 고칠 글은 받기 전에 쓰기 시작하면 받은 글로 채우지 못하니, 받는 동안 막아 둔다.
  final loading = useState(id != null);

  // clientId를 화면이 열려 있는 동안 유지한다.
  ref.watch(qtWriteViewModelProvider);

  final viewModel = ref.read(qtWriteViewModelProvider.notifier);

  // 불러온 기도 시간. 타이머는 여기에 이어서 센다.
  final prayed = useState(Duration.zero);

  void restorePrayer() =>
      prayed.value = Duration(seconds: int.tryParse(prayerSeconds.text) ?? 0);

  void close() => context.canPop()
      ? context.pop(true)
      : context.go(id == null ? "/devotion" : "/devotion/$id");

  Future<Map<String, String>?> load(int id) async {
    final post = await viewModel.edit(id);

    if (!context.mounted) return null;

    loading.value = false;

    prayed.value = Duration(
      seconds: int.tryParse(post?["prayerSeconds"] ?? "") ?? 0,
    );

    if (post == null) {
      showAppSnackBar(context, "QT를 불러오지 못했어요");

      close();
    }

    return post;
  }

  // 새로 쓸 때: 쓰던 글을 이어 쓰면 마지막으로 쓴 칸부터 보여 주고(쓴 칸이 없으면 기도부터),
  // 본문이 비어 있으면 바로 고르게 한다 (고르지 않으면 닫는다).
  Future<void> pickFirst() async {
    restorePrayer();

    if (passage.text.trim().isNotEmpty) {
      final written = DevotionType.qt.sections.lastIndexWhere(
        (s) => sections[s.key]!.text.trim().isNotEmpty,
      );

      // 칸 순서는 기도(0)·읽기(1) 다음부터라 둘을 더한다. 쓴 칸이 없으면 기도부터.
      step.value = written < 0 ? 0 : written + 2;

      return;
    }

    await picker.pick();

    if (context.mounted && passage.text.trim().isEmpty) close();
  }

  final draft = useDevotionDraft(
    label: "QT",
    inputs: inputs,
    read: id == null ? viewModel.readDraft : () => load(id),
    resume: id == null ? viewModel.resumeDraft : () {},
    discard: id == null ? viewModel.discardDraft : () async {},
    write: viewModel.autosave,
    confirm: id == null,
    onReady: id == null ? pickFirst : null,
  );

  // 쓰던 글 저장 뒤·다시 그리기 앞에 둔다: 훅은 거꾸로 정리되어, 화면을 닫을 때 타이머가 마지막 기도 시간을 먼저 넣고
  // 그 뒤 쓰던 글이 그 시간까지 저장한다 (다시 그리기는 이미 떼어져 있다).
  final prayer = usePrayerTimer(
    save: (_, elapsed) => prayerSeconds.text = "${elapsed.inSeconds}",
    offset: prayed.value,
    // 재는 동안 15초마다 넣으면 자동 저장이 그때마다 PATCH한다. 멈출 때·다음·백그라운드·닫을 때만 넣는다.
    every: null,
  );

  // 입력할 때마다 다시 그려서 다음·저장 버튼과 나가기 확인이 입력을 따라간다.
  useListenable(useMemoized(() => Listenable.merge(inputs.values)));

  // 기도·읽기 다음에 글 칸들.
  final total = DevotionType.qt.sections.length + 2;

  final section = step.value < 2
      ? null
      : DevotionType.qt.sections[step.value - 2];

  final blank =
      section != null &&
      DevotionListFormatter.isBlank(sections[section.key]!.text);

  // 읽기에서 보여 줄 본문 (소제목 포함). 본문이 바뀔 때만 다시 받는다.
  final reading = usePassageReading(ref, passage.text.trim());

  final last = step.value == total - 1;

  // 기도 칸에서 아직 기도를 시작하지 않았으면, 다음 버튼이 기도 시작이 된다.
  final startPrayer = step.value == 0 && !prayer.started && !prayer.running;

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

  // 본문을 바꾸면 기도 시간만 남기고 글 칸을 비운 뒤, 기도 다음 칸(읽기)부터 다시 한다.
  Future<void> pickPassage() async {
    if (!await picker.pick()) return;

    prayer.stop();

    step.value = 1;

    for (final s in sections.values) {
      s.clear();
    }
  }

  void next() {
    if (startPrayer) return prayer.toggle();

    // 기도 칸을 떠나면 기도(시간·음악)를 멈춘다.
    prayer.stop();

    step.value++;
  }

  return (
    editing: id != null,
    loading: loading.value,
    step: step.value,
    total: total,
    label: section?.label ?? (step.value == 0 ? "기도" : "읽기"),
    field: section == null
        ? null
        : (hint: _hints[section.key]!, input: sections[section.key]!),
    chapters: reading.data,
    chaptersLoading: reading.connectionState != ConnectionState.done,
    prayer: (
      time: prayer.time,
      progress: prayer.progress,
      running: prayer.running,
      toggle: prayer.toggle,
    ),
    done: done.value,
    passage: passage.text.trim(),
    pickPassage: pickPassage,
    close: close,
    sending: sending.value,
    draftSaving: draft.saving,
    saveDraft: draft.saveNow,
    nextLabel: startPrayer
        ? "기도 시작"
        : last
        ? "저장"
        : null,
    next: passage.text.trim().isEmpty || blank || sending.value
        ? null
        : last
        ? save
        : next,
    prev: step.value == 0 || sending.value ? null : () => step.value--,
  );
}
