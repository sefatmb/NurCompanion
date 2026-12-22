import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_companion/theme/app_theme.dart';
import 'package:nur_companion/widgets/nur_ui.dart';

Widget _app(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('a feature tile shows its label and opens when tapped', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        NurFeatureTile(
          label: 'Qibla',
          asset: 'assets/icons/qibla.svg',
          onTap: () => taps++,
        ),
      ),
    );
    expect(find.text('Qibla'), findsOneWidget);
    await tester.tap(find.text('Qibla'));
    expect(taps, 1);
  });

  testWidgets('the teal header with the skyline draws its content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const SizedBox(
          width: 360,
          height: 240,
          child: NurHeaderBackground(child: Text('Header')),
        ),
      ),
    );
    expect(find.text('Header'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the number star shows its number', (tester) async {
    await tester.pumpWidget(_app(const NurNumberMedallion(114)));
    expect(find.text('114'), findsOneWidget);
  });

  test('top bars are white with a dark title on every page', () {
    final theme = buildAppTheme();
    expect(theme.appBarTheme.backgroundColor, Colors.white);
    expect(theme.appBarTheme.foregroundColor, AppColors.textDark);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
  });
}
