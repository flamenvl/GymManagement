import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/demo_activity_repository.dart';
import '../models/activity_stats.dart';
import '../models/gym_class.dart';
import '../theme/app_theme.dart';
import '../widgets/class_card.dart';
import 'class_details_screen.dart';
import '../data/repositories/demo_booking_repository.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenBookings,
    required this.bookingRepository,
    required this.userName,
    ActivityRepository? activityRepository,
  }) : activityRepository =
            activityRepository ?? const DemoActivityRepository();

  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenBookings;
  final DemoBookingRepository bookingRepository;
  final ActivityRepository activityRepository;
  final String userName;

  late final Future<ActivityStats> _activityStatsFuture =
      activityRepository.getActivityStats();

  // Find the next scheduled class.
  _UpcomingWorkout? _getNextWorkout() {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    for (int offset = 0; offset < 14; offset++) {
      final date = today.add(Duration(days: offset));

      final classesForDay = demoClasses.where((item) {
        if (!item.weekdays.contains(date.weekday)) {
          return false;
        }

        final parts = item.time.split(':');
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);

        final classTime = DateTime(
          date.year,
          date.month,
          date.day,
          hour,
          minute,
        );

        return classTime.isAfter(now);
      }).toList();

      if (classesForDay.isNotEmpty) {
        classesForDay.sort(
          (a, b) => a.time.compareTo(b.time),
        );

        return _UpcomingWorkout(
          item: classesForDay.first,
          date: date,
        );
      }
    }

    return null;
  }

  String _formatDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${weekdays[date.weekday - 1]}, '
        '${months[date.month - 1]} ${date.day}';
  }

  // Load activity statistics.
  Widget _buildActivitySection() {
    return FutureBuilder<ActivityStats>(
      future: _activityStatsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Could not load activity statistics. '
              'Please try again later.',
              style: TextStyle(color: AppTheme.muted),
            ),
          );
        }

        return _ActivityDashboard(
          stats: snapshot.data!,
        );
      },
    );
  }

  // Open class details.
  void _openWorkout(
    BuildContext context,
    GymClass item,
    DateTime date,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClassDetailsScreen(
          item: item,
          isBooked: bookingRepository.isBooked(item, date),
          onBookingChanged: () {
            if (bookingRepository.isBooked(item, date)) {
              final matchingBookings = bookingRepository.bookings
                  .where((booking) =>
                      booking.id ==
                      '${item.title}_${item.time}_${item.trainer}_'
                          '${date.year}-${date.month}-${date.day}')
                  .toList();

              if (matchingBookings.isNotEmpty) {
                bookingRepository.cancel(matchingBookings.first);
              }
            } else {
              bookingRepository.book(item, date);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextWorkout = _getNextWorkout();
    final now = DateTime.now();

    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Welcome section
          const Text(
            'GMS FITNESS',
            style: TextStyle(
              color: AppTheme.accent,
              fontSize: 10,
              letterSpacing: 2.4,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '$greeting, ${userName.split(' ').first}',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            _formatDate(now),
            style: const TextStyle(
              color: AppTheme.muted,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Ready to get stronger today?',
            style: TextStyle(
              color: AppTheme.muted,
            ),
          ),

          const SizedBox(height: 23),

          // Membership card
          _membership(),

          const SizedBox(height: 25),

          // Next workout
          const Text(
            'Your next workout',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 12),

          if (nextWorkout != null)
            _nextWorkoutCard(context, nextWorkout)
          else
            _emptyWorkoutCard(),

          const SizedBox(height: 25),

          // Activity dashboard
          _buildActivitySection(),

          const SizedBox(height: 25),

          // Quick actions
          const Text(
            'Quick actions',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  title: 'Schedule',
                  icon: Icons.calendar_month,
                  onTap: () => onNavigate(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  title: 'My Bookings',
                  icon: Icons.confirmation_number_outlined,
                  onTap: onOpenBookings,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  title: 'Membership',
                  icon: Icons.card_membership,
                  onTap: () => onNavigate(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  title: 'Profile',
                  icon: Icons.person_outline,
                  onTap: () => onNavigate(3),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // Popular classes
          const Text(
            'Popular classes',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 12),

          ...demoClasses.take(2).map(
                (item) => ClassCard(
                  item: item,
                  onTap: () {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);

                    DateTime date = today;

                    while (!item.weekdays.contains(date.weekday) ||
                        DateTime(
                          date.year,
                          date.month,
                          date.day,
                          int.parse(item.time.split(':')[0]),
                          int.parse(item.time.split(':')[1]),
                        ).isBefore(now)) {
                      date = date.add(const Duration(days: 1));
                    }

                    _openWorkout(context, item, date);
                  },
                  onBook: () {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);

                    DateTime date = today;

                    while (!item.weekdays.contains(date.weekday) ||
                        DateTime(
                          date.year,
                          date.month,
                          date.day,
                          int.parse(item.time.split(':')[0]),
                          int.parse(item.time.split(':')[1]),
                        ).isBefore(now)) {
                      date = date.add(const Duration(days: 1));
                    }

                    _openWorkout(context, item, date);
                  },
                ),
              ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // Membership card
  static Widget _membership() {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF3A4B2D),
            Color(0xFF1A2118),
          ],
        ),
        border: Border.all(
          color: AppTheme.accent.withValues(alpha: .3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'YOUR MEMBERSHIP',
                style: TextStyle(
                  color: AppTheme.accent,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Icon(
                Icons.verified,
                color: AppTheme.accent,
              ),
            ],
          ),
          SizedBox(height: 18),
          Text(
            'Premium Unlimited',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Active · Valid until 15 December 2026',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NEXT PAYMENT',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 9,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                '€39.99',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          SizedBox(height: 5),
          Text(
            '15 December 2026',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // Next workout card
  Widget _nextWorkoutCard(
    BuildContext context,
    _UpcomingWorkout workout,
  ) {
    final item = workout.item;

    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(19),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openWorkout(context, item, workout.date),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(
                  item.image,
                  width: double.infinity,
                  height: 155,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _formatDate(workout.date),
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: AppTheme.accent,
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        item.time,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Icon(
                        Icons.timer_outlined,
                        color: AppTheme.accent,
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        item.duration,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        color: AppTheme.muted,
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Trainer: ${item.trainer}',
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward,
                        color: AppTheme.accent,
                        size: 19,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Empty workout state
  Widget _emptyWorkoutCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(19),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.event_available_outlined,
            color: AppTheme.accent,
            size: 35,
          ),
          SizedBox(height: 10),
          Text(
            'No upcoming workouts',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Visit the Schedule tab to explore classes.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.muted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// Activity dashboard
class _ActivityDashboard extends StatelessWidget {
  const _ActivityDashboard({
    required this.stats,
  });

  final ActivityStats stats;

  String _differenceLabel(int difference) {
    if (difference > 0) {
      return '+$difference vs last month';
    }

    if (difference < 0) {
      return '$difference vs last month';
    }

    return 'Same as last month';
  }

  String _hoursDifferenceLabel(double difference) {
    if (difference > 0) {
      return '+${difference.toStringAsFixed(1)} h vs last month';
    }

    if (difference < 0) {
      return '${difference.toStringAsFixed(1)} h vs last month';
    }

    return 'Same as last month';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your activity',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _ActivityMetricCard(
                title: 'WORKOUTS',
                value: '${stats.monthlyWorkouts}',
                icon: Icons.fitness_center,
                comparison: _differenceLabel(
                  stats.workoutsDifference,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActivityMetricCard(
                title: 'TRAINING TIME',
                value: '${stats.trainingHours.toStringAsFixed(1)} h',
                icon: Icons.access_time,
                comparison: _hoursDifferenceLabel(
                  stats.hoursDifference,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _ActivityMetricCard(
                title: 'UPCOMING BOOKINGS',
                value: '${stats.upcomingBookings}',
                icon: Icons.event_available_outlined,
                comparison: 'Scheduled classes',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActivityMetricCard(
                title: 'CURRENT STREAK',
                value: '${stats.currentStreak} days',
                icon: Icons.local_fire_department_outlined,
                comparison: 'Keep it going!',
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Monthly goal
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(19),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Monthly goal',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${(stats.monthlyGoalProgress * 100).round()}%',
                    style: const TextStyle(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: stats.monthlyGoalProgress,
                  minHeight: 9,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.accent,
                  ),
                ),
              ),
              const SizedBox(height: 9),
              Text(
                '${stats.monthlyWorkouts} of '
                '${stats.monthlyGoal} workouts completed',
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Individual activity metric card
class _ActivityMetricCard extends StatelessWidget {
  const _ActivityMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.comparison,
  });

  final String title;
  final String value;
  final IconData icon;
  final String comparison;

  @override
  Widget build(BuildContext context) {
    final isPositive = comparison.startsWith('+');

    return Container(
      constraints: const BoxConstraints(
        minHeight: 125,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppTheme.accent,
            size: 20,
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.muted,
              fontSize: 9,
              letterSpacing: .5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            comparison,
            style: TextStyle(
              color: isPositive ? AppTheme.accent : AppTheme.muted,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

// Quick action button
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                color: AppTheme.accent,
                size: 21,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.muted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Upcoming workout data
class _UpcomingWorkout {
  const _UpcomingWorkout({
    required this.item,
    required this.date,
  });

  final GymClass item;
  final DateTime date;
}
