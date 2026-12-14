import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

part "my_info_view_model.g.dart";

/// 내 정보에 보여줄 프로필 (앱을 켤 때 미리 불러온 것). 로그아웃하면 라우터가 로그인 화면으로 보낸다.
@riverpod
class MyInfoViewModel extends _$MyInfoViewModel {
  @override
  Future<Profile?> build() => ref.watch(myProfileProvider.future);

  /// 실패하면 [ProfileFailure] 또는 네트워크 오류를 던진다.
  Future<void> changeNickname(String nickname) async {
    await ref.read(profileRepositoryProvider).updateNickname(nickname);

    // 마이페이지 카드도 같은 프로필을 보므로 함께 새로 불러온다.
    ref.invalidate(myProfileProvider);
  }

  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();

  /// 성공하면 로그아웃된 것과 같아 라우터가 로그인 화면으로 보낸다.
  Future<void> withdraw() => ref.read(authRepositoryProvider).withdraw();
}
