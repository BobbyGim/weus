import "package:flutter/services.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/hooks/hooks.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";

/// 그룹 설정의 하위 화면: 경로 이름 → 제목.
const groupSettingsSections = {
  "invite": "초대 코드",
  "public": "공개 설정",
  "requests": "가입 신청",
  "members": "멤버",
};

/// 그룹 설정의 상태와 동작. [data]는 설정 ViewModel 그대로, [categoryNames]는
/// 카테고리 id를 이름으로 바꾼 것. [busy]는 요청 처리 중 ([useRequestRunner]).
/// [deletes]: 혼자 남은 owner라 나가면 그룹이 삭제된다.
/// 나가기·내보내기는 아래에서 올라오는 액션시트로 묻고, 결과는 스낵바로 알린다.
/// [section]이 null이면 메뉴 화면, 아니면 그 하위 화면 ([groupSettingsSections]).
/// owner 전용 하위 화면을 owner가 아닌 사람이 열면 메뉴 화면을 보여 준다.
/// [open]은 하위 화면으로 들어간다. 하위 화면들은 같은 ViewModel을 함께 쓴다.
({
  String? section,
  String title,
  String back,
  void Function(String section) open,
  AsyncValue<({GroupDetail detail, List<JoinRequest> requests})> data,
  List<String> categoryNames,
  bool busy,
  bool deletes,
  void Function(String code) copyCode,
  void Function(bool isPublic) setPublic,
  void Function(JoinRequest request, {required bool approve}) decide,
  void Function(GroupMember member) remove,
  void Function() leave,
  void Function() edit,
  void Function() refresh,
})
useGroupSettingsPage(WidgetRef ref, int groupId, String? requested) {
  final context = useContext();

  final (:busy, :run) = useRequestRunner();

  final provider = groupSettingsViewModelProvider(groupId);

  final data = ref.watch(provider);

  final viewModel = ref.read(provider.notifier);

  final detail = data.value?.detail;

  final categoryNames = detail?.categoryNames ?? const [];

  // owner 전용 화면은 owner일 때만 (모르는 값이나 권한 없음 → 메뉴).
  final section = switch (requested) {
    "invite" || "members" => requested,
    "public" || "requests" when detail?.isOwner ?? true => requested,
    _ => null,
  };

  // 하위 화면 → 메뉴 → 그룹 홈 순서로 나간다 (딥링크로 바로 열었을 때).
  final back = section == null ? "/group/$groupId" : "/group/$groupId/settings";

  // 아직 못 불러온 동안에도 하위 화면 제목은 보이게 한다.
  final title = groupSettingsSections[section] ?? "그룹 설정";

  // 혼자 남은 owner가 나가면 그룹이 삭제된다.
  final deletes =
      detail != null && detail.isOwner && detail.members.length == 1;

  void copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));

    showAppSnackBar(context, "초대 코드를 복사했어요", icon: LucideIcons.circleCheck);
  }

  Future<void> leave() async {
    if (detail!.isOwner && detail.members.length > 1) {
      showAppSnackBar(context, "다른 멤버가 있으면 그룹장은 나갈 수 없어요");

      return;
    }

    final ok = await showAppConfirmSheet(
      context,
      title: deletes ? "그룹을 삭제할까요?" : "그룹에서 나갈까요?",
      message: deletes
          ? "그룹장이 나가면 그룹이 삭제되고, 글과 댓글도 더 이상 볼 수 없어요."
          : "나간 뒤에도 초대 코드로 다시 가입 신청할 수 있어요.",
      action: deletes ? "삭제하고 나가기" : "나가기",
    );

    if (!ok || !await run(viewModel.leave) || !context.mounted) return;

    showAppSnackBar(context, deletes ? "그룹을 삭제했어요" : "그룹에서 나왔어요");

    context.go("/group");
  }

  // 그룹 수정: 저장하면 수정 VM이 공용 그룹 정보를 갱신해서 여기서 다시 부르지 않는다.
  void edit() => context.push("/group/$groupId/edit");

  Future<void> remove(GroupMember member) async {
    final ok = await showAppConfirmSheet(
      context,
      title: "${member.name}님을 내보낼까요?",
      message: "내보낸 뒤에도 다시 가입 신청할 수 있고, 받을지는 그룹장이 정해요.",
      action: "내보내기",
    );

    if (!ok ||
        !await run(() => viewModel.removeMember(member.userId)) ||
        !context.mounted) {
      return;
    }

    showAppSnackBar(context, "${member.name}님을 내보냈어요");
  }

  // 공개로 바꾸면 그룹 찾기에 누구나 보이게 되니 그때만 묻는다.
  Future<void> setPublic(bool isPublic) async {
    if (isPublic) {
      final ok = await showAppConfirmSheet(
        context,
        title: "공개 그룹으로 바꿀까요?",
        message: "그룹 찾기에서 누구나 이 그룹을 보고 가입 신청할 수 있어요.",
        action: "공개로 바꾸기",
        destructive: false,
      );

      if (!ok) return;
    }

    await run(() => viewModel.setPublic(isPublic));
  }

  Future<void> decide(JoinRequest request, {required bool approve}) async {
    // 거절은 되돌릴 수 없어서 묻는다. 수락은 바로.
    if (!approve) {
      final ok = await showAppConfirmSheet(
        context,
        title: "${request.name}님의 가입 신청을 거절할까요?",
        message: "거절한 뒤에도 다시 가입 신청할 수 있어요.",
        action: "거절",
      );

      if (!ok) return;
    }

    final done = await run(
      () => approve
          ? viewModel.approve(request.id)
          : viewModel.reject(request.id),
    );

    if (done && context.mounted) {
      showAppSnackBar(
        context,
        approve ? "${request.name}님이 그룹에 들어왔어요" : "가입 신청을 거절했어요",
      );
    }
  }

  return (
    section: section,
    title: title,
    back: back,
    open: (section) => context.push("/group/$groupId/settings/$section"),
    data: data,
    categoryNames: categoryNames,
    busy: busy,
    deletes: deletes,
    copyCode: copyCode,
    setPublic: setPublic,
    decide: decide,
    remove: remove,
    leave: leave,
    edit: edit,
    refresh: viewModel.refresh,
  );
}
