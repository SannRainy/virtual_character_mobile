import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sign_language_scanner/presentation/pages/home_page.dart';
import 'package:sign_language_scanner/presentation/pages/scan_page.dart';
import 'package:sign_language_scanner/presentation/pages/result_page.dart';
import 'package:sign_language_scanner/presentation/pages/history_page.dart';
import 'package:sign_language_scanner/presentation/pages/settings_page.dart';
import 'package:sign_language_scanner/presentation/pages/tutorial_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/home',
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const HomePage(),
        ),
      ),
      GoRoute(
        path: '/scan',
        name: 'scan',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const ScanPage(),
        ),
      ),
      GoRoute(
        path: '/result',
        name: 'result',
        pageBuilder: (context, state) {
          final result = state.extra as Map<String, dynamic>;
          return MaterialPage(
            key: state.pageKey,
            child: ResultPage(result: result),
          );
        },
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const HistoryPage(),
        ),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const SettingsPage(),
        ),
      ),
      GoRoute(
        path: '/tutorial',
        name: 'tutorial',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const TutorialPage(),
        ),
      ),
    ],
  );
});