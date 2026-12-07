abstract interface class PrayerRepository {
  /// 기도 한 번([sessionId])의 누적 초를 저장한다. 처음이면 기록이 생기고, 이미 더 큰 값이 있으면 서버가 무시한다.
  Future<void> saveSeconds(String sessionId, int seconds);
}
