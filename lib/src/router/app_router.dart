import "package:cupertino_ui/cupertino_ui.dart";
import "package:flutter/foundation.dart";
import "package:go_router/go_router.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/presentation/pages/pages.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "auth_redirect.dart";
import "bottom_sheet_page.dart";
import "deep_link_redirect.dart";
import "sheet_page.dart";

part "app_router.g.dart";

/// 앱 라우터. 라우트 표만 두고, redirect 로직은 이 폴더의 다른 파일에 둔다.
/// auth redirect는 provider를 `ref.watch`할 수 있다.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final rootKey = GlobalKey<NavigatorState>();

  final auth = ref.watch(authRepositoryProvider);

  final toAuth = authRedirect(auth);

  late final GoRouter router;

  final toDeepLink = deepLinkRedirect(() => router);

  router = GoRouter(
    navigatorKey: rootKey,
    // 디버그 빌드에서 go·push·redirect를 콘솔에 찍는다.
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) =>
        toAuth(context, state) ?? toDeepLink(context, state),
    routes: [
      // 로그인 화면과 탭(홈)은 서로 갈아끼우는 화면이라 슬라이드 없이 바뀐다.
      GoRoute(
        path: "/signin",
        pageBuilder: (_, state) =>
            NoTransitionPage(key: state.pageKey, child: const SignInPage()),
        routes: [
          GoRoute(
            path: "signup",
            pageBuilder: (_, state) =>
                CupertinoPage(key: state.pageKey, child: const SignUpPage()),
          ),
        ],
      ),

      // 기도 시간 재기. 탭(셸) 밖의 전체 화면이라 push로 열고 닫으면 연 화면으로 돌아간다.
      GoRoute(
        path: "/prayer",
        pageBuilder: (_, state) =>
            CupertinoPage(key: state.pageKey, child: const PrayerPage()),
      ),

      // 마이페이지. 탭이 아니라 탭 헤더의 프로필 버튼(AppHeader)에서 push로 연다.
      // 내 정보·알림 설정은 그 위에 push로 쌓는다.
      GoRoute(
        path: "/mypage",
        pageBuilder: (_, state) =>
            CupertinoPage(key: state.pageKey, child: const MyPage()),
        routes: [
          GoRoute(
            path: "info",
            pageBuilder: (_, state) =>
                CupertinoPage(key: state.pageKey, child: const MyInfoPage()),
          ),

          GoRoute(
            path: "notifications",
            pageBuilder: (_, state) => CupertinoPage(
              key: state.pageKey,
              child: const NotificationSettingsPage(),
            ),
          ),
        ],
      ),

      // 하단 탭(헤더는 각 탭 화면 안의 AppHeader). indexedStack이라 탭마다 상태를 기억한다.
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, state, shell) => NoTransitionPage(
          key: state.pageKey,
          child: AppShell(shell: shell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/",
                builder: (_, _) => const HomePage(),
                routes: [
                  GoRoute(
                    path: "qt/new",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => CupertinoPage(
                      key: state.pageKey,
                      child: const QtWritePage(),
                    ),
                  ),

                  GoRoute(
                    path: "pbs/new",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => CupertinoPage(
                      key: state.pageKey,
                      child: const PbsWritePage(),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 성경 본문. 보고 있는 곳은 주소가 아니라 기기에 저장한다 (biblePlaceProvider).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/bible",
                builder: (_, _) => const BiblePage(),
                routes: [
                  // 성경·장·절 고르기. 절까지 고르면 닫히고 성경 탭이 그곳을 보여 준다.
                  GoRoute(
                    path: "select",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => CupertinoPage(
                      key: state.pageKey,
                      child: const BibleSelectPage(),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // QT·PBS 목록. ?tab=pbs면 PBS 탭을 보여 준다.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/devotion",
                builder: (_, state) => DevotionPage(
                  pbs: state.uri.queryParameters["tab"] == "pbs",
                ),
                routes: [
                  // QT·PBS 상세와 그 위의 수정 (?type=qt면 QT, 아니면 PBS).
                  GoRoute(
                    path: ":id",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => CupertinoPage(
                      key: state.pageKey,
                      child: DevotionDetailPage(
                        // 숫자가 아니면 없는 글로 연다.
                        id: int.tryParse(state.pathParameters["id"]!) ?? 0,
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: "edit",
                        parentNavigatorKey: rootKey,
                        pageBuilder: (_, state) {
                          final id =
                              int.tryParse(state.pathParameters["id"]!) ?? 0;

                          return CupertinoPage(
                            key: state.pageKey,
                            child: state.uri.queryParameters["type"] == "qt"
                                ? QtWritePage(id: id)
                                : PbsWritePage(id: id),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/group",
                builder: (_, _) => const GroupPage(),
                routes: [
                  GoRoute(
                    path: "new",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => CupertinoPage(
                      key: state.pageKey,
                      child: const GroupCreatePage(),
                    ),
                  ),

                  GoRoute(
                    path: "join",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => CupertinoPage(
                      key: state.pageKey,
                      child: const GroupJoinPage(),
                    ),
                  ),

                  GoRoute(
                    path: "explore",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => CupertinoPage(
                      key: state.pageKey,
                      // 검색어는 주소의 쿼리로 (?q=러닝).
                      child: GroupExplorePage(
                        query: state.uri.queryParameters["q"] ?? "",
                      ),
                    ),
                    routes: [
                      // 모임 미리보기는 아래에서 올라오는 iOS 시트 (아래로 끌면 닫힌다).
                      GoRoute(
                        path: ":id",
                        parentNavigatorKey: rootKey,
                        pageBuilder: (_, state) => SheetPage(
                          key: state.pageKey,
                          builder: (_, controller) => GroupPreviewPage(
                            // 숫자가 아니면 없는 모임으로 연다.
                            groupId:
                                int.tryParse(state.pathParameters["id"]!) ?? 0,
                            scrollController: controller,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // new·join·explore보다 뒤에 둬야 그 경로가 id로 잡히지 않는다.
                  GoRoute(
                    path: ":id",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => SheetPage(
                      key: state.pageKey,
                      builder: (_, controller) => GroupDetailPage(
                        // 숫자가 아니면 없는 모임으로 연다.
                        groupId: int.tryParse(state.pathParameters["id"]!) ?? 0,
                        scrollController: controller,
                      ),
                    ),
                    routes: [
                      // 그룹 설정 (그룹 홈의 ⚙에서): 초대 코드·멤버·나가기, owner는 관리.
                      GoRoute(
                        path: "settings",
                        parentNavigatorKey: rootKey,
                        pageBuilder: (_, state) => CupertinoPage(
                          key: state.pageKey,
                          child: GroupSettingsPage(
                            groupId:
                                int.tryParse(state.pathParameters["id"]!) ?? 0,
                          ),
                        ),
                        routes: [
                          // 설정 하위 화면: invite·public·requests·members.
                          GoRoute(
                            path: ":section",
                            parentNavigatorKey: rootKey,
                            pageBuilder: (_, state) => CupertinoPage(
                              key: state.pageKey,
                              child: GroupSettingsPage(
                                groupId:
                                    int.tryParse(state.pathParameters["id"]!) ??
                                    0,
                                section: state.pathParameters["section"],
                              ),
                            ),
                          ),
                        ],
                      ),

                      GoRoute(
                        path: "post/new",
                        parentNavigatorKey: rootKey,
                        pageBuilder: (_, state) => CupertinoPage(
                          key: state.pageKey,
                          child: GroupPostNewPage(
                            groupId:
                                int.tryParse(state.pathParameters["id"]!) ?? 0,
                          ),
                        ),
                      ),

                      // post/new 뒤에 둬야 new가 글 id로 잡히지 않는다.
                      GoRoute(
                        path: "post/:postId",
                        parentNavigatorKey: rootKey,
                        pageBuilder: (_, state) => CupertinoPage(
                          key: state.pageKey,
                          child: GroupPostPage(
                            groupId:
                                int.tryParse(state.pathParameters["id"]!) ?? 0,
                            postId:
                                int.tryParse(state.pathParameters["postId"]!) ??
                                0,
                          ),
                        ),
                      ),

                      // 모임 수정 (모임장만, 그룹 설정에서). 일정 등록처럼 바텀시트.
                      GoRoute(
                        path: "edit",
                        parentNavigatorKey: rootKey,
                        pageBuilder: (_, state) => BottomSheetPage(
                          key: state.pageKey,
                          builder: (_) => GroupEditPage(
                            groupId:
                                int.tryParse(state.pathParameters["id"]!) ?? 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/schedule",
                builder: (_, state) =>
                    SchedulePage(add: state.uri.queryParameters["add"] == "1"),
                routes: [
                  // 일정 상세. 공동일정은 내 일정과 id가 겹칠 수 있어 ?shared=1로 구분한다.
                  GoRoute(
                    path: ":id",
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) => CupertinoPage(
                      key: state.pageKey,
                      child: ScheduleDetailPage(
                        // 숫자가 아니면 없는 일정으로 연다.
                        scheduleId:
                            int.tryParse(state.pathParameters["id"]!) ?? 0,
                        shared: state.uri.queryParameters["shared"] == "1",
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  // 디버그 빌드에서 이동이 끝날 때마다 현재 주소를 찍는다.
  if (kDebugMode) {
    router.routerDelegate.addListener(
      () => debugPrint(
        "[router] ${router.routerDelegate.currentConfiguration.uri}",
      ),
    );
  }

  // 로그인·로그아웃하면 redirect를 다시 돌려 로그인 화면과 홈 사이를 옮긴다.
  final signedIn = auth.watchSignedIn().listen((_) => router.refresh());

  ref.onDispose(signedIn.cancel);

  return router;
}
