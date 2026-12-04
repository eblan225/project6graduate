import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project6graduate/models/degree_timeline.dart';
import 'package:project6graduate/schedules/welcome_screen.dart';
import 'package:project6graduate/ui/app_theme.dart';

void main() {
  testWidgets('degree timeline visual summary updates from the start year', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    DegreeTimeline? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppStyle.theme,
        home: WelcomeScreen(onContinue: (value) => result = value),
      ),
    );

    expect(find.text('Semester 1 of 8'), findsOneWidget);
    expect(
      find.text(
        'Enter your first semester year to see your estimated final term.',
      ),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    final startYearField = find.byKey(const Key('firstSemesterYearField'));
    expect(startYearField, findsOneWidget);
    await tester.enterText(startYearField, '2026');
    await tester.pumpAndSettle();

    final renderedText = tester
        .widgetList<Text>(find.byType(Text))
        .map((widget) => widget.data)
        .whereType<String>()
        .toList();
    expect(
      renderedText,
      contains(
        'Final term · Spring 2030 · 7 semesters after your current term.',
      ),
      reason: 'Rendered text: ${renderedText.join(' | ')}',
    );
    expect(result, isNull);
    expect(tester.takeException(), isNull);
  });
}
