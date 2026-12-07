import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

class NotificationSettingsPage extends HookWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = useNotificationSettingsPage();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: const AppBackButton(fallback: "/mypage"),
        title: const Text("알림 설정"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text("푸시 알림"),
                  value: settings.push,
                  onChanged: settings.onPushChanged,
                ),

                const Divider(),

                // shortcut: 일정 알림을 보내고 설정을 저장할 곳이 아직 없어 꺼 둔다,
                // 생기면 NotificationSettingsViewModel에서 켜고 끈다.
                // 눌러도 저장되지 않는 스위치를 켜진 것처럼 보이지 않게 한다.
                const SwitchListTile(
                  title: Text("일정 알림"),
                  subtitle: Text("준비 중이에요"),
                  value: false,
                  onChanged: null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
