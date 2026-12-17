import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

/// QT 한 장: 본문(성경 구절), 쓴 날, 묵상.
typedef QtNote = ({String passage, DateTime date, String meditation});

/// QT·PBS 목록: 두 탭([tabs], 0 = QT, 1 = PBS)과 지금 탭의 이름([label]), 그 탭의 작성 화면을 여는 [write],
/// QT 목록([qts], 최근 것이 위).
({TabController tabs, String label, VoidCallback write, List<QtNote> qts})
useDevotionPage({required bool pbs}) {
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

  final isPbs = tabs.index == 1;

  return (
    tabs: tabs,
    label: isPbs ? "PBS" : "QT",
    // 목록 위에 쌓아서 작성을 닫으면 목록으로 돌아온다.
    write: () => context.push(isPbs ? "/pbs/new" : "/qt/new"),
    // shortcut: QT 저장소가 아직 없어 늘 빈 목록(빈 화면 안내), 저장을 만들면 VM에서 불러온 목록으로.
    qts: const [],
  );
}
