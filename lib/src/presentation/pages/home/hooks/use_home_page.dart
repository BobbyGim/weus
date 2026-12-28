import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons_600.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/utils/utils.dart";

import "../view_models/view_models.dart";

/// 홈 QT·PBS 카드 하나. [done]이면 오른쪽 위에 체크가 나오고, 누르면 그 기록 목록으로 간다.
typedef HomeWrite = ({
  IconData icon,
  String label,
  String caption,
  bool done,
  VoidCallback onTap,
});

/// 홈: QT·PBS 쓰기 묶음([writes], 위에서부터 QT, PBS),
/// 바로가기 메뉴([menus], 최대 4개, 순서대로 왼쪽부터).
/// 이번 주 PBS([pbsWeek]: 본문 "창세기 1:1-31", 기간 "12월 21일 ~ 12월 27일").
/// 불러오는 중이면 본문·기간이 null인 채로 주어 카드 자리는 처음부터 보이게 하고,
/// 관리자가 정하지 않았거나 못 불러왔으면 [pbsWeek] 자체가 null(카드 없음).
/// QT는 오늘, PBS는 이번 주에 다 썼는지를 서버에서 받아 온다. 불러오는 중이거나 실패하면 안 쓴 것으로 보여 준다.
/// 전체 화면은 자기 탭으로 바꾸지 않고 홈 위에 쌓아서(push) 닫으면 홈으로 돌아온다.
/// 주소는 원래 탭 아래 그대로라 딥링크로 열면 그 탭 위에 열린다.
({
  List<HomeWrite> writes,
  ({String? passage, String? period})? pbsWeek,
  List<({IconData icon, String label, VoidCallback onTap})> menus,
})
useHomePage(WidgetRef ref) {
  final context = useContext();

  final weekAsync = ref.watch(homeViewModelProvider);

  final week = weekAsync.value;

  // 어디서든 QT(또는 PBS)를 저장하면 작성 화면이 그 종류만 invalidate해서, 그쪽 요청만 다시 나간다.
  final qtDone =
      ref.watch(devotionDoneProvider(DevotionType.qt)).value ?? false;

  final pbsDone =
      ref.watch(devotionDoneProvider(DevotionType.pbs)).value ?? false;

  // 작성 화면은 홈 위에 쌓는다.
  void write(DevotionType type) => context.push("/${type.name}/new");

  return (
    writes: [
      (
        icon: LucideIcons600.bookHeart,
        label: "QT 쓰기",
        caption: "묵상하고 적용하기",
        done: qtDone,
        onTap: qtDone
            ? () => context.go("/devotion")
            : () => write(DevotionType.qt),
      ),

      (
        icon: LucideIcons600.bookSearch,
        label: "PBS 쓰기",
        caption: "관찰 · 해석 · 적용",
        done: pbsDone,
        onTap: pbsDone
            ? () => context.go("/devotion?tab=pbs")
            : () => write(DevotionType.pbs),
      ),
    ],
    pbsWeek: week == null
        ? (weekAsync.isLoading && !weekAsync.hasValue
              ? (passage: null, period: null)
              : null)
        : (
            passage: week.passage,
            period:
                "${formatMonthDay(week.start)} ~ ${formatMonthDay(week.end)}",
          ),
    menus: [
      (
        icon: LucideIcons600.search,
        label: "그룹 찾기",
        onTap: () => context.push("/group/explore"),
      ),

      (
        icon: LucideIcons600.plus,
        label: "그룹 만들기",
        onTap: () => context.push("/group/new"),
      ),

      (
        icon: LucideIcons600.bookOpenText,
        label: "QT·PBS",
        onTap: () => context.go("/devotion"),
      ),

      (
        icon: LucideIcons600.handHeart,
        label: "기도",
        onTap: () => context.push("/prayer"),
      ),
    ],
  );
}
