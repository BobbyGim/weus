import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/hooks/hooks.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";
import "../widgets/widgets.dart";

/// 내 정보: [name]·[email]·[nickname] (불러오는 동안은 빈 값, 실패하면 안내. 이름·이메일은
/// 바꿀 수 없다), [editNickname]
/// (닉네임 변경 시트, 프로필을 불러온 뒤에만 있다)과 [signOut] (확인을 받은 뒤 로그아웃, 실패하면 스낵바).
/// [withdraw]는 확인을 받은 뒤 회원 탈퇴. [busy]는 요청 중, [busyLabel]은 그 문구.
({
  String name,
  String email,
  String nickname,
  VoidCallback? editNickname,
  VoidCallback signOut,
  VoidCallback withdraw,
  bool busy,
  String busyLabel,
})
useMyInfoPage(WidgetRef ref) {
  final context = useContext();

  final profile = ref.watch(myInfoViewModelProvider);

  final current = profile.value?.nickname;

  final missing = profile.hasError ? "불러오지 못했어요" : "";

  final request = useRequestRunner();

  final busyLabel = useState("로그아웃 중");

  Future<void> withdraw() async {
    final ok = await showAppConfirmSheet(
      context,
      title: "회원 탈퇴",
      message:
          "탈퇴하면 이 계정으로 다시 로그인할 수 없어요. 쓴 글과 일정은 남고, "
          "같은 이메일로는 7일 뒤에 새로 가입할 수 있어요.",
      action: "탈퇴하기",
    );

    if (!ok) return;

    busyLabel.value = "탈퇴 중";

    // 성공하면 라우터가 로그인 화면으로 보낸다.
    await request.run(ref.read(myInfoViewModelProvider.notifier).withdraw);
  }

  Future<void> signOut() async {
    final ok = await showAppConfirmSheet(
      context,
      title: "로그아웃",
      message: "로그아웃할까요?",
      action: "로그아웃",
    );

    if (!ok) return;

    busyLabel.value = "로그아웃 중";

    // 성공하면 라우터가 로그인 화면으로 보낸다.
    await request.run(ref.read(myInfoViewModelProvider.notifier).signOut);
  }

  return (
    name: profile.value?.name ?? missing,
    email: profile.value?.email ?? missing,
    nickname: current ?? missing,
    editNickname: current == null
        ? null
        : () => showModalBottomSheet<void>(
            context: context,
            // 키보드가 올라오면 시트도 같이 올라오게.
            isScrollControlled: true,
            builder: (_) => MyInfoNicknameSheet(current: current),
          ),
    signOut: signOut,
    withdraw: withdraw,
    busy: request.busy,
    busyLabel: busyLabel.value,
  );
}
