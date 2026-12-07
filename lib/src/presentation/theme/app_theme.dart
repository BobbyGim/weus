import "package:cupertino_ui/cupertino_ui.dart"
    show CupertinoPageTransitionsBuilder;
import "package:material_ui/material_ui.dart";

import "app_colors.dart";
import "app_tokens.dart";

const _scheme = appColorScheme;

/// 앱 전체 고정폭 숫자: 날짜·시간·개수의 자릿수가 위아래로 맞는다.
const _tabularFigures = [FontFeature.tabularFigures()];

/// Pretendard scale tuned for Korean: tighter tracking on large sizes,
/// 1.5 line height for body copy. Colors come from the color scheme.
const _textTheme = TextTheme(
  displayLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 40,
    fontWeight: .w800,
    height: 1.2,
    letterSpacing: -1.0,
  ),
  displayMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 32,
    fontWeight: .w700,
    height: 1.25,
    letterSpacing: -0.8,
  ),
  displaySmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 28,
    fontWeight: .w700,
    height: 1.3,
    letterSpacing: -0.6,
  ),
  headlineLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 24,
    fontWeight: .w700,
    height: 1.35,
    letterSpacing: -0.5,
  ),
  headlineMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 22,
    fontWeight: .w700,
    height: 1.35,
    letterSpacing: -0.4,
  ),
  headlineSmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 20,
    fontWeight: .w700,
    height: 1.4,
    letterSpacing: -0.3,
  ),
  titleLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 18,
    fontWeight: .w600,
    height: 1.4,
    letterSpacing: -0.3,
  ),
  titleMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 16,
    fontWeight: .w600,
    height: 1.45,
    letterSpacing: -0.2,
  ),
  titleSmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 14,
    fontWeight: .w600,
    height: 1.45,
    letterSpacing: -0.1,
  ),
  bodyLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 16,
    fontWeight: .w400,
    height: 1.5,
    letterSpacing: -0.2,
  ),
  bodyMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 15,
    fontWeight: .w400,
    height: 1.5,
    letterSpacing: -0.1,
  ),
  bodySmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 13,
    fontWeight: .w400,
    height: 1.45,
    letterSpacing: 0,
  ),
  labelLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 15,
    fontWeight: .w600,
    height: 1.3,
    letterSpacing: -0.1,
  ),
  labelMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 13,
    fontWeight: .w500,
    height: 1.3,
    letterSpacing: 0,
  ),
  labelSmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 12,
    fontWeight: .w500,
    height: 1.3,
    letterSpacing: 0,
  ),
);

const _buttonShape = RoundedRectangleBorder(
  borderRadius: .all(.circular(AppRadius.md)),
);

const _buttonSize = Size(64, 52);

const _buttonPadding = EdgeInsets.symmetric(horizontal: AppSpacing.xl);

final _inputBorder = OutlineInputBorder(
  borderRadius: .circular(AppRadius.md),
  borderSide: .none,
);

// A getter, not a `final`: a top-level final is built once, so hot reload
// would keep showing the old theme until a full restart.
ThemeData get appTheme => ThemeData(
  fontFamily: "Pretendard",
  colorScheme: _scheme,
  textTheme: _textTheme,
  scaffoldBackgroundColor: _scheme.surface,

  // Android slides pages in from the side too, like iOS.
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  ),

  appBarTheme: AppBarTheme(
    backgroundColor: _scheme.surface,
    foregroundColor: _scheme.onSurface,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: _textTheme.titleLarge?.copyWith(
      color: _scheme.onSurface,
      fontFamily: "Pretendard",
    ),
    // 헤더 버튼을 그룹 홈 위 버튼(GroupHeroButton)과 같게: 24 아이콘(Material·Lucide
    // 표준), 버튼 가운데가 가장자리에서 40 (16 여백 + 48 터치 영역의 절반).
    // 왼쪽은 80 칸 가운데, 오른쪽은 16 여백.
    leadingWidth: 80,
    actionsPadding: const EdgeInsets.only(right: AppSpacing.lg),
    iconTheme: IconThemeData(color: _scheme.onSurface, size: 24),
    actionsIconTheme: IconThemeData(color: _scheme.onSurface, size: 24),
  ),

  // Primary blue = the one main action on a screen.
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: _buttonSize,
      padding: _buttonPadding,
      shape: _buttonShape,
      textStyle: _textTheme.labelLarge,
      disabledBackgroundColor: _scheme.surfaceContainerHigh,
      disabledForegroundColor: AppColors.gray400,
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: _buttonSize,
      padding: _buttonPadding,
      shape: _buttonShape,
      textStyle: _textTheme.labelLarge,
      foregroundColor: _scheme.onSurface,
      side: BorderSide(color: _scheme.outline),
    ),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      shape: _buttonShape,
      textStyle: _textTheme.labelLarge,
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _scheme.surfaceContainerLow,
    contentPadding: const .symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md + 2,
    ),
    hintStyle: _textTheme.bodyLarge?.copyWith(color: _scheme.onSurfaceVariant),
    // 칸 바탕이 화면 바탕과 거의 같아서 얇은 테두리로 경계를 보여준다.
    border: _inputBorder.copyWith(
      borderSide: BorderSide(color: _scheme.outlineVariant),
    ),
    enabledBorder: _inputBorder.copyWith(
      borderSide: BorderSide(color: _scheme.outlineVariant),
    ),
    focusedBorder: _inputBorder.copyWith(
      borderSide: BorderSide(color: _scheme.primary, width: 1.5),
    ),
    errorBorder: _inputBorder.copyWith(
      borderSide: BorderSide(color: _scheme.error),
    ),
    focusedErrorBorder: _inputBorder.copyWith(
      borderSide: BorderSide(color: _scheme.error, width: 1.5),
    ),
  ),

  // 테두리 없이 옅은 회색 면으로만 구분한다 (흰 카드 + 회색 테두리는 쓰지 않음).
  cardTheme: CardThemeData(
    color: _scheme.surfaceContainer,
    elevation: 0,
    margin: .zero,
    shape: RoundedRectangleBorder(borderRadius: .circular(AppRadius.lg)),
  ),

  chipTheme: ChipThemeData(
    shape: const StadiumBorder(),
    side: .none,
    showCheckmark: false,
    backgroundColor: _scheme.surfaceContainer,
    selectedColor: _scheme.secondary,
    // 고른 칩(ink 배경)은 흰 글씨. FilterChip은 secondaryLabelStyle을 안 써서
    // 글자색을 상태로 정한다.
    labelStyle: _textTheme.labelMedium?.copyWith(
      color: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.white
            : _scheme.onSurface,
      ),
    ),
    secondaryLabelStyle: _textTheme.labelMedium?.copyWith(color: Colors.white),
  ),

  // Selected tab is ink, not blue: blue is reserved for actions.
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: _scheme.surface,
    elevation: 0,
    height: 64,
    indicatorColor: Colors.transparent,
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        size: 24,
        color: states.contains(WidgetState.selected)
            ? _scheme.secondary
            : AppColors.gray600,
      ),
    ),
    // 선택 안 된 탭도 읽히게 gray600(대비 약 6:1). 선택은 색에 더해 굵기로도 구분한다.
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? _textTheme.labelSmall?.copyWith(
              color: _scheme.secondary,
              fontWeight: FontWeight.w700,
            )
          : _textTheme.labelSmall?.copyWith(color: AppColors.gray600),
    ),
  ),

  dividerTheme: DividerThemeData(
    color: _scheme.outlineVariant,
    thickness: 1,
    space: 1,
  ),

  snackBarTheme: SnackBarThemeData(
    behavior: .floating,
    backgroundColor: _scheme.inverseSurface,
    contentTextStyle: _textTheme.bodyMedium?.copyWith(
      color: _scheme.onInverseSurface,
    ),
    shape: RoundedRectangleBorder(borderRadius: .circular(AppRadius.md)),
  ),

  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: _scheme.surface,
    showDragHandle: true,
    dragHandleColor: _scheme.outline,
    shape: const RoundedRectangleBorder(
      borderRadius: .vertical(top: .circular(AppRadius.xl)),
    ),
  ),

  dialogTheme: DialogThemeData(
    backgroundColor: _scheme.surface,
    shape: RoundedRectangleBorder(borderRadius: .circular(AppRadius.xl)),
    titleTextStyle: _textTheme.titleLarge?.copyWith(color: _scheme.onSurface),
    contentTextStyle: _textTheme.bodyMedium?.copyWith(
      color: _scheme.onSurfaceVariant,
    ),
  ),
);
