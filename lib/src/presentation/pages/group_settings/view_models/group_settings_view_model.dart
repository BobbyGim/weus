import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

part "group_settings_view_model.g.dart";

/// 그룹 설정: 그룹 상세(초대 코드·멤버, 그룹 홈에서 불러온 [groupDetailProvider]를
/// 그대로 쓴다)와 (owner면) 들어온 가입 신청.
/// 요청이 실패하면 [GroupFailure] 또는 네트워크 오류를 던진다.
@riverpod
class GroupSettingsViewModel extends _$GroupSettingsViewModel {
  @override
  Future<({GroupDetail detail, List<JoinRequest> requests})> build(
    int groupId,
  ) async {
    final detail = await ref.watch(groupDetailProvider(groupId).future);

    final requests = detail.isOwner
        ? await ref.read(groupRepositoryProvider).fetchJoinRequests(groupId)
        : const <JoinRequest>[];

    return (detail: detail, requests: requests);
  }

  GroupRepository get _repository => ref.read(groupRepositoryProvider);

  // 그룹 정보가 바뀌면 이 VM과 그룹 홈이 따라서 다시 불러온다.
  void _detailChanged() => ref.invalidate(groupDetailProvider(groupId));

  Future<void> refresh() async {
    _detailChanged();

    await future;
  }

  Future<void> setPublic(bool isPublic) async {
    await _repository.setPublic(groupId, isPublic);

    _detailChanged();
  }

  Future<void> approve(int requestId) async {
    await _repository.approveJoinRequest(requestId);

    _membersChanged();
  }

  // 멤버는 그대로라 가입 신청만 다시 불러온다 (그룹 정보는 그대로 쓴다).
  Future<void> reject(int requestId) async {
    await _repository.rejectJoinRequest(requestId);

    ref.invalidateSelf();

    // 모임 탭 카드의 가입 신청 수도 줄어든다.
    ref.invalidate(myGroupsProvider);
  }

  Future<void> removeMember(String userId) async {
    await _repository.removeMember(groupId, userId);

    _membersChanged();
  }

  // 나가면 이 그룹은 더 못 읽으니 다시 불러오지 않는다 (화면이 모임 탭으로 돌아간다).
  Future<void> leave() async {
    await _repository.leave(groupId);

    ref.invalidate(myGroupsProvider);
  }

  // 멤버 목록(그룹 홈 인원 수 포함)과 모임 탭의 인원 수를 다시 불러온다.
  void _membersChanged() {
    _detailChanged();

    ref.invalidate(myGroupsProvider);
  }
}
