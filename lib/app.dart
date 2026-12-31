import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/age/age_selection_screen.dart';
import 'features/category/category_screen.dart';
import 'features/game/order/order_screen.dart';
import 'features/game/scramble/scramble_screen.dart';
import 'features/home/home_screen.dart';
import 'features/arcade/arcade_screen.dart';
import 'shared/widgets/music_lifecycle.dart';
import 'features/learn/learn_screen.dart';
import 'features/level_complete/level_complete_screen.dart';
import 'features/result/result_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/splash/splash_screen.dart';

/// splash -> age selection -> home -> category -> game -> result -> level
/// complete, with settings reachable from home.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splashPath,
    routes: <RouteBase>[
      GoRoute(
        path: '/arcade',
        builder: (context, state) => const ArcadeScreen(),
      ),
      GoRoute(
        path: '/learn',
        name: AppRoutes.learn,
        builder: (context, state) => const LearnScreen(),
      ),
      GoRoute(
        path: AppRoutes.splashPath,
        name: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.agePath,
        name: AppRoutes.age,
        builder: (context, state) => const AgeSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.homePath,
        name: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.categoryPath,
        name: AppRoutes.category,
        builder: (context, state) => const CategoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.scramblePath,
        name: AppRoutes.scramble,
        builder: (context, state) => const ScrambleScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderPath,
        name: AppRoutes.order,
        builder: (context, state) => const OrderScreen(),
      ),
      GoRoute(
        path: AppRoutes.resultPath,
        name: AppRoutes.result,
        builder: (context, state) => const ResultScreen(),
      ),
      GoRoute(
        path: AppRoutes.levelCompletePath,
        name: AppRoutes.levelComplete,
        builder: (context, state) => const LevelCompleteScreen(),
      ),
      GoRoute(
        path: AppRoutes.settingsPath,
        name: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});

class NedWordApp extends ConsumerWidget {
  const NedWordApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      builder: (context, child) => MusicLifecycle(child: child!),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
