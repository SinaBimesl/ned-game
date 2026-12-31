import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ned_word/core/constants/app_strings.dart';

import 'app_flow_test.dart' show bootApp, leaveSplash;

void main() {
  testWidgets('a small phone with large text supports the main learning flow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await bootApp(tester);
    await leaveSplash(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(AppStrings.kids));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Word studio'), 250);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Word studio'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Reveal word · نمایش معنی'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reveal word · نمایش معنی'));
    await tester.pumpAndSettle();
    expect(find.text('گربه'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
