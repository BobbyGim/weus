import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";

part "home_view_model.g.dart";

/// 홈의 이번 주 PBS 본문과 기간 (관리자가 정하지 않았으면 null). PBS 작성 화면도 같이 쓰는 [pbsWeekProvider]를 본다.
/// QT·PBS 완료 여부는 작성 화면도 같이 쓰는 [devotionDoneProvider]가 따로 맡는다.
@riverpod
class HomeViewModel extends _$HomeViewModel {
  @override
  Future<({String passage, DateTime start, DateTime end})?> build() =>
      ref.watch(pbsWeekProvider.future);
}
