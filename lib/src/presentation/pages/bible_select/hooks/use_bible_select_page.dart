import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

/// 구약 마지막 책(말라기) id.
const _oldTestamentLast = 39;

/// 성경 선택: 위 탭([steps], 0 성경 · 1 장 · 2 절)으로 단계를 오가고, 고르면 다음 탭으로 넘어간다.
/// 처음엔 지금 보고 있는 책·장이 골라져 있다. [book]은 책 목록을 받기 전엔 null.
/// [testaments]는 성경 탭 안의 구약·신약 (칩 버튼 [testament]·[pickTestament]과 좌우 넘기기가 같이 쓴다).
/// [chapter]가 null이면 아직 장을 안 고른 것.
/// 절까지 고르면 성경 탭의 위치를 바꾸고 이 화면을 닫는다.
({
  TabController steps,
  TabController testaments,
  int testament,
  void Function(int index) pickTestament,
  AsyncValue<BibleBooks> books,
  BibleBook? book,
  int? chapter,
  Set<int> verses,
  void Function(BibleBook book) pickBook,
  void Function(int chapter) pickChapter,
  void Function(int verse) pickVerse,
  VoidCallback refresh,
})
useBibleSelectPage(WidgetRef ref) {
  final context = useContext();

  final current = ref.watch(biblePlaceProvider).value;

  final books = ref.watch(bibleBooksProvider);

  final vsync = useSingleTickerProvider();

  final vsync2 = useSingleTickerProvider();

  // flutter_hooks의 useTabController는 옛 material 패키지용이라 직접 만든다.
  final steps = useMemoized(() => TabController(length: 3, vsync: vsync));

  final testaments = useMemoized(
    () => TabController(
      length: 2,
      vsync: vsync2,
      initialIndex: (current?.bookId ?? 1) > _oldTestamentLast ? 1 : 0,
    ),
  );

  useEffect(() {
    return () {
      steps.dispose();

      testaments.dispose();
    };
  }, const []);

  // 좌우로 넘겨도 칩이 따라 바뀌게 다시 그린다.
  useListenable(testaments);

  // 고른 책 id·장. 처음엔 지금 보고 있는 곳.
  final bookId = useState(current?.bookId ?? 1);

  final chapter = useState<int?>(current?.chapter ?? 1);

  final value = books.value;

  final book = value == null
      ? null
      : [
          ...value.oldTestament,
          ...value.newTestament,
        ].where((b) => b.id == bookId.value).firstOrNull;

  // TabBarView는 넘어가는 동안 새 내용을 반영하지 않아, 바로 넘기면 이전 책의 장이 보였다가
  // 바뀐다. 고른 값으로 다시 그린 다음 프레임에 넘긴다.
  void moveTo(int step) => WidgetsBinding.instance.addPostFrameCallback(
    (_) => steps.animateTo(step),
  );

  return (
    steps: steps,
    testaments: testaments,
    testament: testaments.index,
    pickTestament: testaments.animateTo,
    books: books,
    book: book,
    chapter: chapter.value,
    // 성경 탭에서 보고 있는 장을 고른 상태면 그때 고른 절을 표시한다.
    verses:
        current != null &&
            current.bookId == bookId.value &&
            current.chapter == chapter.value
        ? current.verses
        : const {},
    pickBook: (b) {
      bookId.value = b.id;

      // 책이 바뀌면 장은 새로 고른다.
      chapter.value = null;

      moveTo(1);
    },
    pickChapter: (c) {
      chapter.value = c;

      moveTo(2);
    },
    pickVerse: (v) {
      ref.read(biblePlaceProvider.notifier).set((
        bookId: bookId.value,
        chapter: chapter.value!,
        verses: {v},
      ));

      context.pop();
    },
    refresh: () => ref.invalidate(bibleBooksProvider),
  );
}
