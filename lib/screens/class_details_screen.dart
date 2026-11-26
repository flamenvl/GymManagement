import 'package:flutter/material.dart';
import '../models/gym_class.dart';
import '../theme/app_theme.dart';

class ClassDetailsScreen extends StatelessWidget {
  const ClassDetailsScreen({
    super.key,
    required this.item,
    required this.isBooked,
    required this.onBookingChanged,
  });

  final GymClass item;
  final bool isBooked;
  final VoidCallback onBookingChanged;

  Future<void> _confirmBooking(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text(
          isBooked ? 'Cancel booking?' : 'Confirm booking?',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          isBooked
              ? 'Do you want to cancel your ${item.title} booking?'
              : 'You are about to book ${item.title} with ${item.trainer}.',
          style: const TextStyle(color: AppTheme.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Go back',
              style: TextStyle(color: AppTheme.muted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accent,
              foregroundColor: AppTheme.background,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isBooked ? 'Cancel booking' : 'Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      onBookingChanged();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableSpots = item.spotsLeft - (isBooked ? 1 : 0);

    final occupancy = (item.capacity - availableSpots) / item.capacity;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        foregroundColor: Colors.white,
        title: const Text(
          'Class Details',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                item.image,
                width: double.infinity,
                height: 175,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 175,
                    color: AppTheme.surfaceLight,
                    child: const Center(
                      child: Icon(
                        Icons.fitness_center,
                        size: 75,
                        color: AppTheme.accent,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            Text(
              item.category,
              style: const TextStyle(
                color: AppTheme.accent,
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 18),
            _infoCard(
              icon: Icons.person_outline,
              title: 'Trainer',
              value: item.trainer,
            ),
            _infoCard(
              icon: Icons.access_time,
              title: 'Time',
              value: item.time,
            ),
            _infoCard(
              icon: Icons.timer_outlined,
              title: 'Duration',
              value: item.duration,
            ),
            const SizedBox(height: 20),
            const Text(
              'About this class',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              item.description,
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Class capacity',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '$availableSpots / ${item.capacity} spots left',
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: occupancy.clamp(0.0, 1.0),
                minHeight: 9,
                backgroundColor: AppTheme.surfaceLight,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppTheme.accent,
                ),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: availableSpots <= 0 && !isBooked
                    ? null
                    : () => _confirmBooking(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isBooked ? AppTheme.surfaceLight : AppTheme.accent,
                  foregroundColor:
                      isBooked ? AppTheme.accent : AppTheme.background,
                  disabledBackgroundColor: AppTheme.surfaceLight,
                  disabledForegroundColor: AppTheme.muted,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  isBooked
                      ? 'Cancel booking'
                      : availableSpots <= 0
                          ? 'Fully booked'
                          : 'Confirm booking',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent, size: 22),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
