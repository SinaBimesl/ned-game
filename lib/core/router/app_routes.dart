import '../../data/models/game_mode.dart';

/// Route names and paths in one place, so screens can navigate to each other
/// without importing each other and creating import cycles.
class AppRoutes {
  const AppRoutes._();

  static const String splash = 'splash';
  static const String age = 'age';
  static const String home = 'home';
  static const String learn = 'learn';
  static const String category = 'category';
  static const String scramble = 'scramble';
  static const String order = 'order';
  static const String result = 'result';
  static const String levelComplete = 'levelComplete';
  static const String settings = 'settings';

  static const String splashPath = '/';
  static const String agePath = '/age';
  static const String homePath = '/home';
  static const String categoryPath = '/category';
  static const String scramblePath = '/scramble';
  static const String orderPath = '/order';
  static const String resultPath = '/result';
  static const String levelCompletePath = '/level-complete';
  static const String settingsPath = '/settings';

  /// The route that plays [mode].
  static String gameFor(GameMode mode) {
    switch (mode) {
      case GameMode.scramble:
        return scramble;
      case GameMode.order:
        return order;
    }
  }
}
