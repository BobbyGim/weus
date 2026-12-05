import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// 그룹 홈의 ⚙에서 여는 그룹 설정. [section]이 없으면 메뉴 화면(요약, 초대 코드·
/// 멤버 메뉴, 맨 아래 나가기), 있으면 그 하위 화면이다.
/// owner는 그룹 수정·공개 설정·가입 신청 수락/거절·멤버 내보내기도 한다
/// (owner는 혼자일 때만 나갈 수 있고, 나가면 그룹이 삭제된다).
class GroupSettingsPage extends HookConsumerWidget {
  const GroupSettingsPage({super.key, required this.groupId, this.section});

  final int groupId;

  final String? section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = useGroupSettingsPage(ref, groupId, section);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final data = page.data;

    final value = data.value;

    final Widget body;

    if (value == null) {
      body = Center(
        child: data.hasError
            ? AppRetry(
                message: data.error is GroupFailure
                    ? (data.error! as GroupFailure).message
                    : "그룹을 불러오지 못했어요",
                onRetry: page.refresh,
              )
            : const CircularProgressIndicator(),
      );
    } else {
      final (detail: current, :requests) = value;

      body = ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        children: switch (page.section) {
          "invite" => [
            const SizedBox(height: AppSpacing.lg),

            GroupSettingsInviteCode(
              code: current.inviteCode,
              onCopy: () => page.copyCode(current.inviteCode),
            ),
          ],

          "public" => [
            const SizedBox(height: AppSpacing.lg),

            GroupSettingsPublicSwitch(
              isPublic: current.isPublic,
              onChanged: page.setPublic,
            ),
          ],

          "requests" => [
            GroupSettingsSection(
              title: "가입 신청 ${requests.length}",
              child: Card(
                child: requests.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          "새 가입 신청이 없어요",
                          style: text.bodyMedium!.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (final request in requests)
                            GroupSettingsRequestTile(
                              request: request,
                              onApprove: () =>
                                  page.decide(request, approve: true),
                              onReject: () =>
                                  page.decide(request, approve: false),
                            ),
                        ],
                      ),
              ),
            ),
          ],

          "members" => [
            GroupSettingsSection(
              title: "멤버 ${current.members.length}명",
              child: Card(
                child: Column(
                  children: [
                    for (final member in current.members)
                      GroupSettingsMemberTile(
                        member: member,
                        onRemove: current.isOwner && !member.isMe
                            ? () => page.remove(member)
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ],

          _ => [
            GroupSettingsSummary(
              detail: current,
              categoryNames: page.categoryNames,
            ),

            const SizedBox(height: AppSpacing.xxl),

            Card(
              child: Column(
                children: [
                  GroupSettingsMenuTile(
                    icon: LucideIcons.ticket,
                    label: "초대 코드",
                    value: current.inviteCode,
                    onTap: () => page.open("invite"),
                  ),

                  if (current.isOwner) ...[
                    GroupSettingsMenuTile(
                      icon: current.isPublic
                          ? LucideIcons.globe
                          : LucideIcons.lock,
                      label: "공개 설정",
                      value: current.isPublic ? "공개" : "비공개",
                      onTap: () => page.open("public"),
                    ),

                    GroupSettingsMenuTile(
                      icon: LucideIcons.userPlus,
                      label: "가입 신청",
                      value: "${requests.length}",
                      highlight: requests.isNotEmpty,
                      onTap: () => page.open("requests"),
                    ),
                  ],

                  GroupSettingsMenuTile(
                    icon: LucideIcons.users,
                    label: "멤버",
                    value: "${current.members.length}명",
                    onTap: () => page.open("members"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            TextButton(
              onPressed: page.leave,
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: Text(page.deletes ? "그룹 삭제하고 나가기" : "그룹 나가기"),
            ),
          ],
        },
      );
    }

    return AppLoadingOverlay(
      loading: page.busy,
      label: "처리 중",
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: AppBackButton(fallback: page.back),
          title: Text(page.title),
          actions: [
            if (page.section == null && (value?.detail.isOwner ?? false))
              IconButton(
                onPressed: page.edit,
                tooltip: "그룹 수정",
                icon: const Icon(LucideIcons.settings),
              ),
          ],
        ),
        body: body,
      ),
    );
  }
}
