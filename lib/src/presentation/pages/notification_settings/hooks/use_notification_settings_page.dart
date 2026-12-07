import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:permission_handler/permission_handler.dart";

/// 푸시 알림 스위치의 on/off. 휴대폰 설정의 알림 권한을 그대로 보여 준다.
({bool push, void Function(bool value) onPushChanged})
useNotificationSettingsPage() {
  final context = useContext();

  final pushStatus = useState<PermissionStatus?>(null);

  Future<void> refresh() async {
    final status = await Permission.notification.status;

    if (context.mounted) pushStatus.value = status;
  }

  useEffect(() {
    refresh();
    return null;
  }, const []);

  // 휴대폰 설정에서 바꾸고 돌아오면 다시 읽는다.
  useOnAppLifecycleStateChange((_, state) {
    if (state == AppLifecycleState.resumed) refresh();
  });

  Future<void> togglePush() async {
    // 아직 물어본 적 없으면 시스템 팝업, 그 외에는 앱이 직접 못 바꾸므로 설정 화면으로 보낸다.
    if (pushStatus.value == PermissionStatus.denied) {
      final result = await Permission.notification.request();

      if (context.mounted) pushStatus.value = result;

      // Android 12 이하처럼 팝업 없이 바로 거부되는 경우.
      if (!result.isPermanentlyDenied) return;
    }

    await openAppSettings();
  }

  final status = pushStatus.value;

  return (
    push: status != null && (status.isGranted || status.isProvisional),
    onPushChanged: (_) => togglePush(),
  );
}
