import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";

/// 마이페이지: 프로필 카드에 쓸 [name]·[email] (불러오는 동안은 빈 값, 실패하면
/// 이름 자리에 안내), [openInfo]는 내 정보, [openMenu]는 메뉴의 화면으로 (경로가
/// null이면 아직 없는 화면이라 "준비 중" 안내).
({
  String name,
  String email,
  VoidCallback openInfo,
  void Function(String? path) openMenu,
})
useMyPage(WidgetRef ref) {
  final context = useContext();

  final profile = ref.watch(myViewModelProvider);

  return (
    name: profile.value?.name ?? (profile.hasError ? "정보를 불러오지 못했어요" : ""),
    email: profile.value?.email ?? "",
    // 마이페이지 위에 쌓아 닫으면 마이페이지로 돌아온다.
    openInfo: () => context.push("/mypage/info"),
    // 눌렀는데 아무 일도 없으면 고장으로 보이니, 아직 없는 화면은 알려 준다.
    openMenu: (path) => path == null
        ? showAppSnackBar(context, "준비 중인 기능이에요")
        : context.push(path),
  );
}
