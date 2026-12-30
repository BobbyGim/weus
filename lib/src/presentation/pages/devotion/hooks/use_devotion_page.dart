import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

import "../view_models/view_models.dart";

/// 한 탭의 목록과 동작. [onScroll]은 목록 끝에 가까워지면 다음 페이지를 불러온다.
typedef DevotionTab = ({
  AsyncValue<DevotionList> data,
  bool Function(ScrollNotification notification) onScroll,
  VoidCallback refresh,
  VoidCallback loadMore,
  ValueChanged<int> open,
});

/// QT·PBS 목록: 두 탭([tabs], 0 = QT, 1 = PBS)과 지금 탭의 이름([label]), 그 탭의 작성 화면을 여는 [write],
/// 탭마다의 목록([qt], [pbs]). 둘 다 같은 테이블에서 type으로 걸러 온다. 탭의 [DevotionTab.open]은 글 상세를 연다.
({
  TabController tabs,
  String label,
  VoidCallback write,
  DevotionTab qt,
  DevotionTab pbs,
})
useDevotionPage(WidgetRef ref, {required bool pbs}) {
  final context = useContext();

  final vsync = useSingleTickerProvider();

  // flutter_hooks의 useTabController는 옛 material 패키지용이라 직접 만든다.
  final tabs = useMemoized(
    () => TabController(length: 2, vsync: vsync, initialIndex: pbs ? 1 : 0),
  );

  useEffect(() => tabs.dispose, [tabs]);

  // 탭 화면은 살아 있으니, 홈 바로가기로 ?tab=이 바뀌어 다시 오면 그 탭으로 옮긴다.
  useEffect(() {
    tabs.animateTo(pbs ? 1 : 0);

    return null;
  }, [pbs]);

  // 탭이 바뀌면 다시 그려서 작성 버튼이 지금 탭을 따라간다.
  useListenable(tabs);

  final type = tabs.index == 1 ? DevotionType.pbs : DevotionType.qt;

  // 한 번이라도 연 탭. 처음엔 보이는 탭만 불러오고, 다른 탭은 넘겨서 열 때 불러온다.
  final opened = useRef(<DevotionType>{})..value.add(type);

  DevotionTab tab(DevotionType type) {
    // 아직 안 연 탭은 provider를 만들지 않는다 (만들면 바로 불러온다).
    if (!opened.value.contains(type)) {
      return (
        data: const AsyncLoading(),
        onScroll: (_) => false,
        refresh: () {},
        loadMore: () {},
        open: (_) {},
      );
    }

    final provider = devotionViewModelProvider(type);

    final data = ref.watch(provider);

    final viewModel = ref.read(provider.notifier);

    return (
      data: data,
      onScroll: (n) {
        final failed = data.value?.failed ?? false;

        if (n.metrics.extentAfter < 600 && !failed) viewModel.loadMore();

        return false;
      },
      refresh: viewModel.refresh,
      loadMore: viewModel.loadMore,
      // 상세(와 그 위의 수정)에서 서버 글이 바뀌었을 때만 돌아와서 다시 불러온다.
      open: (id) async {
        final before = ref.read(devotionRevisionProvider);

        await context.push("/devotion/$id");

        if (ref.read(devotionRevisionProvider) != before) viewModel.refresh();
      },
    );
  }

  final qt = tab(DevotionType.qt);

  final pbsTab = tab(DevotionType.pbs);

  // 목록 위에 쌓아서 작성을 닫으면 목록으로 돌아온다.
  Future<void> write() async {
    final before = ref.read(devotionRevisionProvider);

    await context.push("/${type.name}/new");

    // 쓰는 동안 자동 저장으로 서버에 올라갔으면(저장 버튼을 안 눌러도) 돌아와서 다시 불러온다.
    if (ref.read(devotionRevisionProvider) != before) {
      (type == DevotionType.pbs ? pbsTab : qt).refresh();
    }
  }

  return (
    tabs: tabs,
    label: type == DevotionType.pbs ? "PBS" : "QT",
    write: write,
    qt: qt,
    pbs: pbsTab,
  );
}
