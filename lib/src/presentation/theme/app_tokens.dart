import "package:material_ui/material_ui.dart";

/// 4pt spacing scale. Use these instead of raw numbers in paddings/gaps.
abstract final class AppSpacing {
  static const double xs = 4;

  static const double sm = 8;

  static const double md = 12;

  static const double lg = 16;

  static const double xl = 20;

  static const double xxl = 24;

  static const double xxxl = 32;
}

/// Shape rule: buttons/inputs 12, cards/images 16, sheets/dialogs 20, chips full.
abstract final class AppRadius {
  static const double sm = 8;

  static const double md = 12;

  static const double lg = 16;

  static const double xl = 20;

  static const double full = 999;
}

abstract final class AppShadow {
  /// 회색 바탕 위 흰 카드를 살짝 띄우는 옅은 그림자.
  static const card = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 16, offset: Offset(0, 4)),
  ];
}
