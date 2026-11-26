import '../../models/activity_stats.dart';
import 'activity_repository.dart';

class DemoActivityRepository implements ActivityRepository {
  const DemoActivityRepository();

  @override
  Future<ActivityStats> getActivityStats() async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    return const ActivityStats(
      monthlyWorkouts: 12,
      trainingHours: 8.5,
      upcomingBookings: 4,
      currentStreak: 3,
      monthlyGoal: 16,
      previousMonthWorkouts: 9,
      previousMonthHours: 7.0,
    );
  }
}
