---
paths:
  - "lib/src/presentation/**/*.dart"
  - "lib/main.dart"
---

# Presentation (pages, widgets, hooks)

## 위젯 규칙

- 페이지·위젯의 `build`에는 UI(위젯 배치, 분기, 스타일)만 둔다. 로직(provider watch/listen, 파생 값, 콜백, 내비게이션, 컨트롤러, 로컬 상태)은 페이지/위젯 옆 `hooks/`의 `use<Name>()` 훅으로 옮기고, `ref`가 필요하면 `use<Name>(ref, …)`로 넘긴다 (예: `useGroupDetailPage(ref, groupId)`). 콜백 하나뿐인 아주 작은 위젯은 예외.
- 파일 하나에 위젯 클래스 하나만 둔다 (private `_Foo` 포함). 메뉴와 그 아이템처럼 함께 쓰는 위젯도 파일을 나눈다 (`home_quick_menu.dart` + `home_quick_menu_item.dart`), 파일 이름은 위젯 이름의 snake_case.
- Hooks: `flutter_hooks` + `hooks_riverpod`. Import `package:hooks_riverpod/hooks_riverpod.dart` (re-exports flutter_riverpod; `flutter_riverpod` is not a direct dependency). Widgets needing `ref` + local state (controllers, animations, focus nodes) → `HookConsumerWidget` with `useTextEditingController()` etc. instead of `ConsumerStatefulWidget`; `ref` only → `ConsumerWidget`; neither → `StatelessWidget`. Shared state stays in providers, not hooks.
- Icons: Lucide only (`lucide_icons_flutter`, `import "package:lucide_icons_flutter/lucide_icons.dart";` → `Icon(LucideIcons.calendarDays)`). Never Material `Icons.*` / `CupertinoIcons.*`, and no Material icon widgets (`CloseButton`, `BackButton` → `IconButton` with a Lucide icon). Lucide has no filled variants: show selected/active state with color, not a second icon.
- 헤더(AppBar) 아이콘 버튼의 크기·여백은 `app_theme.dart`의 `appBarTheme`(아이콘 24: Material·Lucide 표준, `leadingWidth: 80`, `actionsPadding` 오른쪽 16)이 정한다. 그룹 홈 위 버튼(`GroupHeroButton`, 44 버튼·24 아이콘·가장자리 16)과 같은 위치다. `leading`·`actions`의 `IconButton`에 `size`·`iconSize`·여백 `SizedBox`·`leadingWidth`를 따로 주지 않는다.
- Font: Pretendard (400/500/600/700/800/900, `assets/fonts/`, OFL license alongside) is the theme default via `ThemeData(fontFamily: 'Pretendard')`. Other weights fall back to synthesized ones. Every `TextTheme` style sets `FontFeature.tabularFigures()` (all digits same width, app-wide) — keep it when adding styles.

## HCI (화면을 설계할 때)

화면·위젯을 만들거나 고칠 때 사람이 실제로 쓰는 상황을 기준으로 판단한다. 아래를 지키지 못하면 이유를 답변에 적는다.

- **누르기 쉬움 (Fitts)**: 터치 영역은 44×44pt 이상. 자주 누르는 주 버튼은 크게, 엄지가 닿는 화면 아래쪽에 둔다. 큰 요소(카드, 타이머 원 등)는 전체를 누를 수 있게 한다.
- **고르기 쉬움 (Hick)**: 한 화면에 주 행동(`FilledButton`)은 하나. 선택지가 많으면 묶거나 단계로 나누고, 자주 쓰는 것을 먼저 둔다.
- **피드백**: 누르면 즉시(100ms 안) 눈에 보이는 반응이 있어야 한다. 1초 넘는 작업은 로딩을 보여 주고, 끝나면 결과(성공·실패)를 알린다.
- **기억보다 알아보기**: 아이콘만으로 뜻이 애매하면 텍스트 라벨을 붙인다. 현재 상태(재생 중, 선택됨 등)는 색·라벨로 화면에 드러낸다.
- **실수 막기**: 삭제·나가기처럼 되돌릴 수 없는 행동은 확인을 받거나 되돌리기를 준다. 위험한 버튼은 주 버튼과 떨어뜨리고 색으로 구분한다.
- **일관성**: 같은 동작은 앱 어디서나 같은 위치·모양·문구로. 새 패턴을 만들기 전에 기존 화면의 방식을 따른다.
- **액션시트 (`CupertinoActionSheet`)**: 선택지끼리는 글자 크기·굵기를 똑같이 둔다 (`isDefaultAction`으로 하나만 굵게 하지 않는다). 닫기(`cancelButton`)는 빨간색 (`CupertinoColors.systemRed`).
- **접근성**: 텍스트 대비 4.5:1 이상, 시스템 글자 크기를 키워도 깨지지 않게. 아이콘 버튼엔 `tooltip`이나 `Semantics` 라벨을 달고, 매초 바뀌는 값은 스크린 리더가 반복해 읽지 않게 막는다.
- **부담 줄이기**: 한 화면엔 한 가지 목적. 필요한 정보만 보이고 나머지는 다음 단계나 상세 화면으로 미룬다.

## Naming

- 화면은 **Page**라고 부른다: `LoginPage` (`LoginView`, `LoginScreen`은 쓰지 않음). 파일은 `pages/<page>/<page>_page.dart`.
- `ViewModel`은 MVVM 용어 그대로 쓴다.

## Pages (MVVM)

| 역할 | 위치 | 하는 일 |
|---|---|---|
| **Model** | `domain/`, `data/` | 데이터와 repository |
| **ViewModel** | `pages/<page>/view_models/` | 화면 상태 보관, repository 호출 |
| **View** | `pages/<page>/<page>_page.dart`, `widgets/` | 렌더링, 이벤트 전달, 내비게이션 |

화면 하나에 ViewModel 하나 (`LoginPage` ↔ `LoginViewModel`).

```dart
// view_models/login_view_model.dart
@riverpod
class LoginViewModel extends _$LoginViewModel {
  @override
  LoginState build() => const LoginState();

  Future<void> signIn() async {
    await ref.read(authRepositoryProvider).signIn(...);
  }
}

// login_page.dart
final state = ref.watch(loginViewModelProvider);

onPressed: () => ref.read(loginViewModelProvider.notifier).signIn(),
```

**ViewModel**
- 상태는 같은 파일의 `@freezed` `LoginState`를 쓴다. 한 가지만 로딩한다면 `AsyncValue<T>`도 된다.
- `BuildContext`, 위젯, `material_ui`를 쓰지 않는다.
- 다른 화면의 ViewModel을 watch하지 않는다. 여러 화면이 같이 쓰는 상태는 별도 provider로 빼고, 각 ViewModel이 그 provider를 watch한다.

**Page**
- 비즈니스 로직과 repository 호출은 넣지 않는다.
- 내비게이션, 스낵바, 다이얼로그는 Page에서 처리한다 (`ref.listen`).
- 텍스트 컨트롤러, 애니메이션, 포커스처럼 UI에서만 쓰는 상태는 ViewModel이 아니라 훅에 둔다.

## Custom Hooks

페이지와 위젯은 **훅을 한 번 호출하고 렌더링만** 한다. 로컬 상태, 파생 값, 콜백, 컨트롤러는 모두 훅으로 옮긴다.

```dart
// widgets/hooks/use_banner.dart
({int current, CarouselOptions options}) useBanner() {
  final current = useState(0);

  final options = CarouselOptions(onPageChanged: (i, _) => current.value = i);

  return (current: current.value, options: options);
}

// widgets/banner.dart
final (:current, :options) = useBanner();
```

- **파일**: 훅마다 파일을 따로 만든다. `Banner` 위젯의 훅은 `use_banner.dart`의 `useBanner()`.
- **위치**: 페이지 훅은 `pages/<page>/hooks/`, 위젯 훅은 그 위젯 옆의 `hooks/`.
- **한 위젯만 쓰는 로직은 그 위젯 훅으로**: 페이지 훅이 계산해서 위젯 하나에만 넘기는 상태·콜백·제스처 처리는 그 위젯 옆 `widgets/hooks/use_<widget>.dart`로 옮기고, 위젯이 직접 훅을 부른다 (`HookWidget`/`HookConsumerWidget`). 페이지는 위젯에 재료(컨트롤러, 현재 값, `onBack` 같은 콜백)만 넘긴다. 예: 그룹 만들기의 가장자리 끌기는 `GroupCreateEdgeSwipe`가 `useGroupCreateEdgeSwipe`를 부른다. 페이지도 같은 값이 필요하면 페이지 훅에 둔다.
- **반환**: 값이 여러 개면 named record로 반환한다.
- **컨트롤러**: `PageController`, `ScrollController` 등은 훅 안에서 만들어 반환한다 (`useMemoized(X.new)`, `usePageController()`). `build()`에서 만들거나 페이지에서 내려주지 않는다.
- **context**가 필요하면 `useContext()`를 쓴다.
- `useState` 같은 기본 훅 하나의 이름만 바꾸는 커스텀 훅은 만들지 않는다.
