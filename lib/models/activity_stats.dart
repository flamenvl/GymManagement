class ActivityStats {
  const ActivityStats({
    required this.monthlyWorkouts,
    required this.trainingHours,
    required this.upcomingBookings,
    required this.currentStreak,
    required this.monthlyGoal,
    required this.previousMonthWorkouts,
    required this.previousMonthHours,
  });

  final int monthlyWorkouts;
  final double trainingHours;
  final int upcomingBookings;
  final int currentStreak;
  final int monthlyGoal;

  final int previousMonthWorkouts;
  final double previousMonthHours;

  double get monthlyGoalProgress {
    if (monthlyGoal <= 0) return 0;

    return (monthlyWorkouts / monthlyGoal).clamp(0.0, 1.0);
  }

  int get workoutsDifference {
    return monthlyWorkouts - previousMonthWorkouts;
  }

  double get hoursDifference {
    return trainingHours - previousMonthHours;
  }
}
