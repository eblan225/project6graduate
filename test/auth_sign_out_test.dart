import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project6graduate/auth/google_auth.dart';
import 'package:project6graduate/auth/sign_in_screen.dart';
import 'package:project6graduate/auth/user_planning_data_cleanup.dart';
import 'package:project6graduate/degree_planning/degree_plan.dart';
import 'package:project6graduate/degree_planning/degree_plan_repository.dart';
import 'package:project6graduate/schedules/schedule.dart';
import 'package:project6graduate/schedules/schedule_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test(
    'sign out removes both planning records but preserves other settings',
    () async {
      final schedules = PreferencesScheduleRepository();
      final degreePlans = PreferencesDegreePlanRepository();
      await schedules.save([
        SemesterSchedule(
          name: 'Fall 2026',
          classes: [ScheduleClass(name: 'MATH 1550')],
        ),
      ]);
      await degreePlans.save(_plan);
      final preferences = SharedPreferencesAsync();
      await preferences.setBool('unrelated_theme_setting', true);
      var identitySignOutCalled = false;

      final auth = GoogleAuth(
        planningDataCleanup: UserPlanningDataCleanup(
          schedules: schedules,
          degreePlans: degreePlans,
        ),
        signOutIdentity: () async {
          expect(await schedules.load(), isEmpty);
          expect(await degreePlans.load(), isNull);
          identitySignOutCalled = true;
        },
      );

      expect(await auth.signOut(), isTrue);
      expect(identitySignOutCalled, isTrue);
      expect(await schedules.load(), isEmpty);
      expect(await degreePlans.load(), isNull);
      expect(await preferences.getBool('unrelated_theme_setting'), isTrue);
      auth.dispose();
    },
  );

  test(
    'a later account cannot load the previous account planning records',
    () async {
      final schedules = PreferencesScheduleRepository();
      final degreePlans = PreferencesDegreePlanRepository();
      await schedules.save([
        SemesterSchedule(name: 'Spring 2027', classes: []),
      ]);
      await degreePlans.save(_plan);
      final auth = GoogleAuth(
        planningDataCleanup: UserPlanningDataCleanup(
          schedules: schedules,
          degreePlans: degreePlans,
        ),
        signOutIdentity: () async {},
      );

      expect(await auth.signOut(), isTrue);

      // The repositories are device-wide; after account A signs out, account B
      // must see empty storage rather than account A's records.
      final accountBSchedules = PreferencesScheduleRepository();
      final accountBDegreePlans = PreferencesDegreePlanRepository();
      expect(await accountBSchedules.load(), isEmpty);
      expect(await accountBDegreePlans.load(), isNull);
      auth.dispose();
    },
  );

  test(
    'cleanup failure cancels sign out and reports that the user is signed in',
    () async {
      var identitySignOutCalled = false;
      final auth = GoogleAuth(
        planningDataCleanup: UserPlanningDataCleanup(
          schedules: _MemoryScheduleRepository(),
          degreePlans: _FailingDegreePlanRepository(),
        ),
        signOutIdentity: () async {
          identitySignOutCalled = true;
        },
      );

      expect(await auth.signOut(), isFalse);
      expect(identitySignOutCalled, isFalse);
      expect(auth.error, contains('You are still signed in'));
      auth.dispose();
    },
  );

  testWidgets('ending a guest preview clears only planning records', (
    tester,
  ) async {
    final schedules = PreferencesScheduleRepository();
    final degreePlans = PreferencesDegreePlanRepository();
    final preferences = SharedPreferencesAsync();
    await schedules.save([
      SemesterSchedule(
        name: 'Fall 2026',
        classes: [ScheduleClass(name: 'MATH 1550')],
      ),
    ]);
    await degreePlans.save(_plan);
    await preferences.setBool('unrelated_theme_setting', true);
    final auth = GoogleAuth(
      planningDataCleanup: UserPlanningDataCleanup(
        schedules: schedules,
        degreePlans: degreePlans,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(auth: auth, child: const Text('Guest planning view')),
      ),
    );
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    expect(find.text('Guest planning view'), findsOneWidget);

    await tester.tap(find.text('End guest preview'));
    await tester.pumpAndSettle();
    expect(find.text('Explore without signing in'), findsOneWidget);
    expect(await schedules.load(), isEmpty);
    expect(await degreePlans.load(), isNull);
    expect(await preferences.getBool('unrelated_theme_setting'), isTrue);

    // A fresh guest preview uses the same device-wide repositories, which are
    // now empty and cannot expose the previous guest's planning data.
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    expect(await PreferencesScheduleRepository().load(), isEmpty);
    expect(await PreferencesDegreePlanRepository().load(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('guest cleanup failure keeps the preview open and explains why', (
    tester,
  ) async {
    final scheduleRepository = _MemoryScheduleRepository()
      ..saved = [SemesterSchedule(name: 'Fall 2026', classes: [])];
    final degreePlanRepository = _FailingDegreePlanRepository(_plan);
    final auth = GoogleAuth(
      planningDataCleanup: UserPlanningDataCleanup(
        schedules: scheduleRepository,
        degreePlans: degreePlanRepository,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: AuthGate(auth: auth, child: const Text('Guest planning view')),
      ),
    );
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End guest preview'));
    await tester.pumpAndSettle();

    expect(find.text('Guest planning view'), findsOneWidget);
    expect(find.textContaining('Guest preview remains open'), findsOneWidget);
    expect((await scheduleRepository.load()).single.name, 'Fall 2026');
    expect(degreePlanRepository.saved, same(_plan));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

final _plan = DegreePlanInput(
  totalCreditsRequired: 120,
  completedCredits: 30,
  currentTermCredits: 15,
  currentTerm: AcademicTerm(2026, AcademicSeason.fall),
  targetTerm: AcademicTerm(2028, AcademicSeason.spring),
  includeSummer: false,
);

class _MemoryScheduleRepository implements ScheduleRepository {
  List<SemesterSchedule> saved = [];

  @override
  Future<void> clear() async {
    saved = [];
  }

  @override
  Future<List<SemesterSchedule>> load() async => saved;

  @override
  Future<void> save(List<SemesterSchedule> schedules) async {
    saved = schedules;
  }
}

class _FailingDegreePlanRepository implements DegreePlanRepository {
  _FailingDegreePlanRepository([this.saved]);

  DegreePlanInput? saved;

  @override
  Future<void> clear() => Future.error(Exception('storage unavailable'));

  @override
  Future<DegreePlanInput?> load() async => saved;

  @override
  Future<void> save(DegreePlanInput input) async {
    saved = input;
  }
}
