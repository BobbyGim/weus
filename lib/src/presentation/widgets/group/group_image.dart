import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 모든 모임이 같이 쓰는 이미지 (사진 대신): 회색 그라데이션 위의 사람 아이콘.
/// 목록 썸네일과 상세 위쪽이 같은 모양이다.
abstract final class GroupImage {
  static const icon = LucideIcons.users;

  static const iconColor = AppColors.primary;

  /// 위에서 아래로 연해지는 회색 (gray300 → gray100).
  static const gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.gray300, AppColors.gray100],
  );

  /// [gradient] 아래쪽에 깔아 흰 글씨가 읽히게 하는 검정 (아래 끝 80%).
  static const scrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0xCC000000)],
  );
}
