import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

/// 본문 고르기 시트: [step] 0 성경 → 1 장 → 2 절을 휠(위아래로 굴리는 목록)로 고른다.
/// [items]는 지금 단계 휠의 글(책 이름, "3장", "16절"), [wheel]은 그 휠. 절 단계에는 끝 절 휠
/// [endWheel]이 옆에 하나 더 있고 글은 [items]와 같다 (끝 절은 시작 절보다 앞일 수 없다).
/// 가운데 칸을 누르거나 [next]를 누르면 다음 단계로, 다른 칸을 누르면([tap]) 그 칸으로 굴러간다.
/// 마지막 단계의 [next]는 고른 본문 [passage]("요한복음 3:16-18")를 돌려주며 닫는다.
({
  int step,
  AsyncValue<BibleBooks> books,
  BibleBook? book,
  int chapter,
  List<String> items,
  FixedExtentScrollController wheel,
  FixedExtentScrollController endWheel,
  String? passage,
  void Function(int index) changed,
  void Function(int index) endChanged,
  void Function(int index) tap,
  void Function(int index) endTap,
  VoidCallback? back,
  VoidCallback? next,
  VoidCallback refresh,
})
useBiblePassageSheet(WidgetRef ref) {
  final context = useContext();

  final books = ref.watch(bibleBooksProvider);

  final step = useState(0);

  // 고른 칸 번호 (모두 0부터).
  final bookIndex = useState(0);

  final chapterIndex = useState(0);

  final start = useState(0);

  final end = useState(0);

  final value = books.value;

  final all = value == null
      ? const <BibleBook>[]
      : [...value.oldTestament, ...value.newTestament];

  final book = all.isEmpty ? null : all[bookIndex.value];

  final chapter = chapterIndex.value + 1;

  final selected = switch (step.value) {
    0 => bookIndex.value,
    1 => chapterIndex.value,
    _ => start.value,
  };

  // 단계가 바뀌면 휠을 새로 만들어 그 단계에서 고른 칸에서 시작한다.
  final wheel = useFixedExtentScrollController(
    initialItem: selected,
    keys: [step.value],
  );

  final endWheel = useFixedExtentScrollController(
    initialItem: end.value,
    keys: [step.value],
  );

  final items = book == null
      ? const <String>[]
      : switch (step.value) {
          0 => [for (final b in all) b.name],
          1 => [for (var i = 1; i <= book.verseCounts.length; i++) "$i장"],
          _ => [for (var i = 1; i <= book.verseCounts[chapter - 1]; i++) "$i절"],
        };

  final passage = book == null || step.value < 2
      ? null
      : "${book.name} $chapter:${start.value + 1}"
            "${end.value > start.value ? "-${end.value + 1}" : ""}";

  void roll(FixedExtentScrollController c, int index) => c.animateToItem(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  final VoidCallback? next = book == null
      ? null
      : switch (step.value) {
          0 => () {
            chapterIndex.value = 0;

            step.value = 1;
          },
          1 => () {
            start.value = end.value = 0;

            step.value = 2;
          },
          _ => () => Navigator.of(context).pop(passage),
        };

  return (
    step: step.value,
    books: books,
    book: book,
    chapter: chapter,
    items: items,
    wheel: wheel,
    endWheel: endWheel,
    passage: passage,
    changed: (i) {
      switch (step.value) {
        case 0:
          bookIndex.value = i;

        case 1:
          chapterIndex.value = i;

        default:
          start.value = i;

          // 시작 절이 끝 절을 넘으면 끝 절도 따라 내려간다.
          if (end.value < i) roll(endWheel, i);
      }
    },
    endChanged: (i) {
      end.value = i;

      // 끝 절이 시작 절보다 앞으로 가면 시작 절도 따라 올라간다.
      if (i < start.value) roll(wheel, i);
    },
    tap: (i) => i == selected && step.value < 2 ? next?.call() : roll(wheel, i),
    endTap: (i) => roll(endWheel, i),
    back: step.value == 0 ? null : () => step.value--,
    next: next,
    refresh: () => ref.invalidate(bibleBooksProvider),
  );
}
