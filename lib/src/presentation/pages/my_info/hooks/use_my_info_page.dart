import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/hooks/hooks.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";
import "../widgets/widgets.dart";

/// 내 정보: [nickname] (불러오는 동안은 빈 값, 실패하면 안내), [editNickname]
/// (닉네임 변경 시트, 프로필을 불러온 뒤에만 있다)과 [signOut] (확인을 받은 뒤 로그아웃, 실패하면 스낵바).
/// [busy]는 로그아웃 요청 중.
({String nickname, VoidCallback? editNickname, VoidCallback signOut, bool busy})
useMyInfoPage(WidgetRef ref) {
  final context = useContext();

  final profile = ref.watch(myInfoViewModelProvider);

  final current = profile.value?.nickname;

  final request = useRequestRunner();

  Future<void> signOut() async {
    final ok = await showAppConfirmSheet(
      context,
      title: "로그아웃",
      message: "로그아웃할까요?",
      action: "로그아웃",
    );

    if (!ok) return;

    // 성공하면 라우터가 로그인 화면으로 보낸다.
    await request.run(ref.read(myInfoViewModelProvider.notifier).signOut);
  }

  return (
    nickname: current ?? (profile.hasError ? "불러오지 못했어요" : ""),
    editNickname: current == null
        ? null
        : () => showModalBottomSheet<void>(
            context: context,
            // 키보드가 올라오면 시트도 같이 올라오게.
            isScrollControlled: true,
            builder: (_) => MyInfoNicknameSheet(current: current),
          ),
    signOut: signOut,
    busy: request.busy,
  );
}
