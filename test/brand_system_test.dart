import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project6graduate/auth/degree_cover.dart';
import 'package:project6graduate/ui/app_theme.dart';

void main() {
  test(
    'brand tokens use the supplied palette and keep logo accents separate',
    () {
      expect(AppStyle.lime, const Color(0xFFAAC83A));
      expect(AppStyle.green, const Color(0xFF1E8846));
      expect(AppStyle.teal, const Color(0xFF17664E));
      expect(AppStyle.blue, const Color(0xFF007CA9));
      expect(AppStyle.navy, const Color(0xFF253D77));
      expect(AppStyle.brandPurple, const Color(0xFF6C5CE8));
      expect(AppStyle.brandPink, const Color(0xFFF16878));
      expect(AppStyle.theme.colorScheme.primary, AppStyle.teal);
    },
  );

  testWidgets('supplied Graduate assets render without overflow on a phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppStyle.theme,
        home: const Scaffold(
          body: SafeArea(
            child: Column(
              children: [GraduateMark(size: 48), GraduateWordmark(height: 48)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('degree cover illustration fits a phone width', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppStyle.theme,
        home: const Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: DegreeCover(compact: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your degree,\nmapped out.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
