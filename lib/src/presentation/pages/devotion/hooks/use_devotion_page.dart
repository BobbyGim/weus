import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

/// QT 한 장: 본문(성경 구절), 쓴 날, 묵상.
typedef QtNote = ({String passage, DateTime date, String meditation});

// shortcut: 저장소가 아직 없어 화면 확인용 가상 QT 10개, 저장을 만들면 VM에서 불러온 목록으로 바꾼다
final _mockQts = [
  for (final (i, (passage, meditation)) in const [
    (
      "요한복음 3:16",
      "하나님이 세상을 이처럼 사랑하셔서 독생자를 주셨다는 말씀 앞에서, 오늘 나도 조건 없이 사랑받고 있음을 다시 기억했다.",
    ),
    (
      "시편 23:1-3",
      "여호와는 나의 목자시니 내게 부족함이 없다. 불안했던 한 주였지만 쉴 만한 물가로 인도하시는 분을 신뢰하기로 했다.",
    ),
    ("빌립보서 4:6-7", "아무것도 염려하지 말고 기도와 간구로 아뢰라. 걱정을 붙잡고 있던 시간을 기도로 바꿔 보자."),
    ("마태복음 6:33", "먼저 그의 나라와 의를 구하라. 해야 할 일 목록보다 하나님과의 시간을 먼저 두는 하루가 되길."),
    ("이사야 40:31", "여호와를 앙망하는 자는 새 힘을 얻으리니. 지친 마음에 독수리 날개 치며 올라가는 그림이 위로가 됐다."),
    ("로마서 8:28", "모든 것이 합력하여 선을 이룬다. 이해되지 않는 일도 하나님의 손 안에 있음을 고백한다."),
    ("잠언 3:5-6", "네 명철을 의지하지 말라. 내 계획대로 되지 않을 때 범사에 그를 인정하는 연습을 해야겠다."),
    ("갈라디아서 5:22-23", "성령의 열매 중 오늘은 오래 참음이 마음에 남았다. 가족에게 한 번 더 참고 부드럽게 말하기."),
    ("요한복음 15:5", "나는 포도나무요 너희는 가지라. 붙어 있지 않으면 아무것도 할 수 없다는 사실을 인정하는 아침."),
    ("시편 46:10", "가만히 있어 내가 하나님 됨을 알지어다. 바쁜 하루 중 잠깐 멈추고 숨 고르는 시간을 가졌다."),
  ].indexed)
    (
      passage: passage,
      date: DateTime(2026, 12, 3).subtract(Duration(days: i)),
      meditation: meditation,
    ),
];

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
    qts: _mockQts,
  );
}
