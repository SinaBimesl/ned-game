import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ned_word/app.dart';
import 'package:ned_word/core/audio/audio_service.dart';
import 'package:ned_word/core/constants/app_constants.dart';
import 'package:ned_word/core/constants/app_strings.dart';
import 'package:ned_word/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> bootApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        sharedPreferencesProvider.overrideWithValue(store),
        audioServiceProvider.overrideWithValue(SilentAudioService()),
      ],
      child: const NedWordApp(),
    ),
  );
  await tester.pump();
}

/// Advances past the splash timer and settles the transition.
Future<void> leaveSplash(WidgetTester tester) async {
  await tester.pump(
    AppConstants.splashDelay + const Duration(milliseconds: 50),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('splash leads a new player to age selection', (tester) async {
    await bootApp(tester);
    expect(find.text(AppConstants.tagline), findsOneWidget);

    await leaveSplash(tester);
    expect(find.text(AppStrings.chooseAge), findsOneWidget);
    expect(find.text(AppStrings.kids), findsOneWidget);
  });

  testWidgets('splash skips age selection for a returning player', (
    tester,
  ) async {
    await bootApp(
      tester,
      prefs: <String, Object>{AppConstants.keyAgeLevel: 'teens'},
    );
    await leaveSplash(tester);

    expect(find.text(AppStrings.chooseAge), findsNothing);
    expect(find.text(AppStrings.play), findsOneWidget);
  });

  testWidgets('picking an age group lands on home', (tester) async {
    await bootApp(tester);
    await leaveSplash(tester);

    await tester.tap(find.text(AppStrings.kids));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.play), findsOneWidget);
    expect(find.textContaining(AppStrings.level), findsWidgets);
  });

  testWidgets('home to category to a scramble game', (tester) async {
    await bootApp(
      tester,
      prefs: <String, Object>{AppConstants.keyAgeLevel: 'kids'},
    );
    await leaveSplash(tester);

    await tester.tap(find.text(AppStrings.play));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.chooseGame), findsOneWidget);
    expect(find.text(AppStrings.scrambleName), findsOneWidget);

    await tester.tap(find.text('Animals'));
    await tester.pumpAndSettle();

    // The scramble board is up: a hint button and tappable letters.
    expect(find.textContaining(AppStrings.hint), findsOneWidget);
    expect(find.text(AppStrings.clear), findsOneWidget);
  });

  testWidgets('word order game renders its prompt', (tester) async {
    await bootApp(
      tester,
      prefs: <String, Object>{AppConstants.keyAgeLevel: 'kids'},
    );
    await leaveSplash(tester);

    await tester.tap(find.text(AppStrings.play));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.orderName));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Numbers'));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.orderPrompt), findsOneWidget);
  });

  testWidgets('settings is reachable and shows the age group', (tester) async {
    await bootApp(
      tester,
      prefs: <String, Object>{AppConstants.keyAgeLevel: 'adults'},
    );
    await leaveSplash(tester);

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.settings), findsWidgets);
    expect(find.text(AppStrings.ageGroup), findsOneWidget);
    expect(find.text(AppStrings.sound), findsOneWidget);
  });
  testWidgets('word studio reveals meanings and saves learned words', (
    tester,
  ) async {
    await bootApp(
      tester,
      prefs: <String, Object>{AppConstants.keyAgeLevel: 'kids'},
    );
    await leaveSplash(tester);
    await tester.scrollUntilVisible(find.text('Word studio'), 250);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Word studio'));
    await tester.pumpAndSettle();
    expect(find.text('What is this?'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Reveal word · نمایش معنی'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reveal word · نمایش معنی'));
    await tester.pumpAndSettle();
    expect(find.text('cat'), findsOneWidget);
    expect(find.text('گربه'), findsOneWidget);
    await tester.ensureVisible(find.text('I know this word'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I know this word'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('learning.known_words'), contains('cat'));
    await tester.ensureVisible(find.text('Next word'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next word'));
    await tester.pumpAndSettle();
    expect(find.text('What is this?'), findsOneWidget);
    expect(find.text('گربه'), findsNothing);
  });
}
