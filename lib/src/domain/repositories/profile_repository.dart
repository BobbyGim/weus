import "../entities/entities.dart";

abstract interface class ProfileRepository {
  /// 로그인한 사람의 프로필.
  Future<Profile> fetchMine();

  /// 내 닉네임을 바꾼다. 겹치거나 형식이 틀리면 [ProfileFailure].
  Future<void> updateNickname(String nickname);
}

/// 프로필 수정 거절. [message]는 사용자에게 그대로 보여줄 문구다.
class ProfileFailure implements Exception {
  const ProfileFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
