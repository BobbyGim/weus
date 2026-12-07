import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../../view_models/view_models.dart";

/// 닉네임 변경 시트. [input]은 지금 닉네임으로 채운 입력칸, [error]는 서버가 거절한
/// 이유 (입력을 바꾸면 지운다). [save]는 2~20자이고 지금과 다르고 저장 중이 아닐 때만
/// 있다. 저장하면 스낵바를 띄우고 닫는다.
({TextEditingController input, String? error, bool saving, VoidCallback? save})
useMyInfoNicknameSheet(WidgetRef ref, String current) {
  final context = useContext();

  final input = useTextEditingController(text: current);

  final saving = useState(false);

  final error = useState<String?>(null);

  // 입력할 때마다 다시 그려서 버튼이 입력을 따라간다.
  useListenable(input);

  final nickname = input.text.trim();

  // 서버 오류는 그 입력에 대한 것이라 입력이 바뀌면 지운다.
  useEffect(() {
    error.value = null;
    return null;
  }, [nickname]);

  Future<void> save() async {
    saving.value = true;

    try {
      await ref.read(myInfoViewModelProvider.notifier).changeNickname(nickname);

      if (!context.mounted) return;

      showAppSnackBar(context, "닉네임을 바꿨어요", icon: LucideIcons.circleCheck);

      Navigator.of(context).pop();
    } on ProfileFailure catch (e) {
      if (context.mounted) error.value = e.message;
    } catch (_) {
      if (context.mounted) showAppSnackBar(context, "잠시 후 다시 시도해 주세요");
    } finally {
      if (context.mounted) saving.value = false;
    }
  }

  // 서버 제약과 같은 길이.
  final valid = nickname.length >= 2 && nickname.length <= 20;

  return (
    input: input,
    error: error.value,
    saving: saving.value,
    save: valid && nickname != current && !saving.value ? save : null,
  );
}
