import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

part "devotion_detail_view_model.g.dart";

/// QT·PBS 글 한 편과 내가 쓴 글인지([isMine]일 때만 고칠 수 있다). 못 받으면 네트워크 오류를 던진다.
@riverpod
class DevotionDetailViewModel extends _$DevotionDetailViewModel {
  @override
  Future<({Devotion devotion, bool isMine})> build(int id) =>
      ref.watch(devotionRepositoryProvider).detail(id);
}
