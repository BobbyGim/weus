import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";

part "prayer_view_model.g.dart";

/// 기도 시간을 서버에 저장한다. 화면을 닫는 순간에도 저장하도록 화면과 함께 사라지지 않게 둔다.
@Riverpod(keepAlive: true)
class PrayerViewModel extends _$PrayerViewModel {
  @override
  void build() {}

  /// 실패는 무시한다: 재는 동안 계속 다시 보내고, 서버는 가장 큰 값만 남긴다.
  // shortcut: 오프라인이면 마지막 저장 이후 시간은 잃는다, 필요해지면 drift에 쌓아 두고 나중에 보낸다.
  Future<void> save(String sessionId, Duration elapsed) async {
    try {
      await ref
          .read(prayerRepositoryProvider)
          .saveSeconds(sessionId, elapsed.inSeconds.clamp(0, 86400));
    } catch (_) {}
  }
}
