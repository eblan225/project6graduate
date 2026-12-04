import '../degree_planning/degree_plan_repository.dart';
import '../schedules/schedule_repository.dart';

/// Clears only the local records owned by the planning features.
class UserPlanningDataCleanup {
  const UserPlanningDataCleanup({
    required this.schedules,
    required this.degreePlans,
  });

  final ScheduleRepository schedules;
  final DegreePlanRepository degreePlans;

  Future<void> clear() async {
    final savedSchedules = await schedules.load();
    final savedDegreePlan = await degreePlans.load();
    try {
      await schedules.clear();
      await degreePlans.clear();
    } on Exception catch (_) {
      final restorationErrors = <Exception>[];
      if (savedSchedules.isNotEmpty) {
        try {
          await schedules.save(savedSchedules);
        } on Exception catch (error) {
          restorationErrors.add(error);
        }
      }
      if (savedDegreePlan != null) {
        try {
          await degreePlans.save(savedDegreePlan);
        } on Exception catch (error) {
          restorationErrors.add(error);
        }
      }
      if (restorationErrors.isNotEmpty) {
        throw const PlanningDataCleanupException(
          'Planning data cleanup failed and could not restore all saved data.',
        );
      }
      rethrow;
    }
  }
}

class PlanningDataCleanupException implements Exception {
  const PlanningDataCleanupException(this.message);

  final String message;

  @override
  String toString() => message;
}
