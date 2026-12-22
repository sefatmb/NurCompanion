// Replaces Flutter's default counter test, which never matched this app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_companion/theme/app_theme.dart';

void main() {
  test('the app theme uses the NurCompanion colours and font', () {
    final theme = buildAppTheme();
    expect(theme.colorScheme.primary, AppColors.teal);
    expect(theme.scaffoldBackgroundColor, AppColors.cream);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
  });

  test('the app name is set', () {
    expect(kAppName, isNotEmpty);
    expect(kAppName, isNot(contains('Muslim Pro')));
  });

  testWidgets('a themed app builds', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: Text(kAppName)),
      ),
    );
    expect(find.text(kAppName), findsOneWidget);
  });
}
