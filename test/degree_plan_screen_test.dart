import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project6graduate/degree_planning/degree_plan.dart';
import 'package:project6graduate/degree_planning/degree_plan_repository.dart';
import 'package:project6graduate/degree_planning/degree_plan_screen.dart';

void main() {
  testWidgets('planner labels and helper copy wrap at larger text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final repository = MemoryDegreePlanRepository(null);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: DegreePlanScreen(repository: repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final decorations = tester
        .widgetList<InputDecorator>(find.byType(InputDecorator))
        .map((input) => input.decoration)
        .toList();
    final totalCredits = decorations.firstWhere(
      (decoration) =>
          decoration.helperText?.startsWith('Use the total') ?? false,
    );
    expect(totalCredits.labelText, 'Total degree credits');
    expect(totalCredits.helperMaxLines, 2);
    final completedCourses = decorations.firstWhere(
      (decoration) =>
          decoration.helperText?.startsWith('Optional. Enter') ?? false,
    );
    expect(completedCourses.labelText, 'Completed course codes');
    expect(completedCourses.helperMaxLines, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows and saves a future-term credit estimate', (tester) async {
    final repository = MemoryDegreePlanRepository(
      const DegreePlanInput(
        totalCreditsRequired: 120,
        completedCredits: 60,
        currentTermCredits: 15,
        currentTerm: AcademicTerm(2026, AcademicSeason.fall),
        targetTerm: AcademicTerm(2028, AcademicSeason.spring),
        includeSummer: false,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: DegreePlanScreen(repository: repository)),
    );
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('45 credits left after this term'),
      find.byType(ListView),
      const Offset(0, -500),
    );

    expect(find.text('45 credits left after this term'), findsOneWidget);
    expect(
      find.text('Plan for about 15 credits per future term across 3 terms.'),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.ensureVisible(find.text('Calculate and save'));
    await tester.tap(find.text('Calculate and save'));
    await tester.pumpAndSettle();
    expect(repository.saved?.completedCredits, 60);
    expect(
      repository.saved?.targetTerm,
      const AcademicTerm(2028, AcademicSeason.spring),
    );
  });

  testWidgets('matches course codes entered with or without a space', (
    tester,
  ) async {
    final repository = MemoryDegreePlanRepository(
      const DegreePlanInput(
        totalCreditsRequired: 120,
        completedCredits: 60,
        currentTermCredits: 15,
        currentTerm: AcademicTerm(2026, AcademicSeason.fall),
        targetTerm: AcademicTerm(2027, AcademicSeason.spring),
        includeSummer: false,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: DegreePlanScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.at(3));
    await tester.enterText(fields.at(3), 'CSC1350');
    await tester.ensureVisible(fields.at(4));
    await tester.enterText(fields.at(4), 'CSC 1350\nCSC 2259');

    final calculate = find.text('Calculate and save');
    await tester.dragUntilVisible(
      calculate,
      find.byType(ListView),
      const Offset(0, -400),
    );
    await tester.tap(calculate);
    await tester.pumpAndSettle();

    final outstandingCourses = find.byWidgetPredicate(
      (widget) =>
          widget is Text && (widget.data?.contains('CSC 2259') ?? false),
    );
    await tester.dragUntilVisible(
      outstandingCourses,
      find.byType(ListView),
      const Offset(0, -400),
    );
    expect(tester.widget<Text>(outstandingCourses).data, 'CSC 2259');
  });

  testWidgets('rejects credits above the degree total before estimating', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final repository = MemoryDegreePlanRepository(null);
    await tester.pumpWidget(
      MaterialApp(home: DegreePlanScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '120');
    await tester.enterText(fields.at(1), '110');
    await tester.enterText(fields.at(2), '15');
    final calculate = find.text('Calculate and save');
    await tester.dragUntilVisible(
      calculate,
      find.byType(ListView),
      const Offset(0, -400),
    );
    await tester.tap(calculate);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Completed and in-progress credits cannot exceed the total credits required.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('credits left after this term'), findsNothing);
    expect(repository.saved, isNull);
  });

  testWidgets('offers retry when estimate storage fails', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final repository = _FailOnceDegreePlanRepository();
    await tester.pumpWidget(
      MaterialApp(home: DegreePlanScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '120');
    await tester.enterText(fields.at(1), '60');
    await tester.enterText(fields.at(2), '15');

    final calculate = find.text('Calculate and save');
    await tester.dragUntilVisible(
      calculate,
      find.byType(ListView),
      const Offset(0, -400),
    );
    await tester.tap(calculate);
    await tester.pumpAndSettle();
    expect(find.text('Retry saving estimate'), findsOneWidget);
    expect(repository.saved, isNull);

    await tester.tap(find.text('Retry saving estimate'));
    await tester.pumpAndSettle();
    expect(find.text('Retry saving estimate'), findsNothing);
    expect(repository.saved, isNotNull);
  });
}

class MemoryDegreePlanRepository implements DegreePlanRepository {
  MemoryDegreePlanRepository(this.saved);

  DegreePlanInput? saved;

  @override
  Future<void> clear() async {
    saved = null;
  }

  @override
  Future<DegreePlanInput?> load() async => saved;

  @override
  Future<void> save(DegreePlanInput input) async {
    saved = input;
  }
}

class _FailOnceDegreePlanRepository implements DegreePlanRepository {
  DegreePlanInput? saved;
  bool _failed = false;

  @override
  Future<void> clear() async {
    saved = null;
  }

  @override
  Future<DegreePlanInput?> load() async => saved;

  @override
  Future<void> save(DegreePlanInput input) async {
    if (!_failed) {
      _failed = true;
      throw StateError('simulated storage failure');
    }
    saved = input;
  }
}
