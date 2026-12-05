import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "repositories/repositories.dart";

part "group_detail_provider.g.dart";

/// 그룹 하나의 상세 (`/groups/:id`). 그룹 홈·설정·수정이 같이 써서, 그룹 홈에서
/// 불러온 값을 설정·수정에서 다시 부르지 않는다. 바꾸는 쪽에서 invalidate하면
/// 보고 있는 화면이 모두 새 값으로 바뀐다.
@riverpod
Future<GroupDetail> groupDetail(Ref ref, int groupId) =>
    ref.watch(groupRepositoryProvider).fetchDetail(groupId);
