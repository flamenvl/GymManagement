import 'package:flutter/material.dart';

import '../data/repositories/demo_booking_repository.dart';
import '../models/class_booking.dart';
import '../theme/app_theme.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({
    super.key,
    required this.bookingRepository,
  });

  final DemoBookingRepository bookingRepository;

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  bool _showUpcoming = true;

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

  Future<void> _cancelBooking(ClassBooking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text(
          'Cancel booking?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Do you want to cancel ${booking.item.title}?',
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
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.bookingRepository.cancel(booking);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your booking has been cancelled.'),
        ),
      );
    }
  }

  Widget _emptyState({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 30,
          vertical: 55,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
              color: AppTheme.accent,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 12,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookingCard(ClassBooking booking) {
    final item = booking.item;
    final isUpcoming = _showUpcoming;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(19),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Image.asset(
                item.image,
                width: double.infinity,
                height: 145,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 145,
                    color: AppTheme.surfaceLight,
                    child: const Center(
                      child: Icon(
                        Icons.fitness_center,
                        size: 45,
                        color: AppTheme.accent,
                      ),
                    ),
                  );
                },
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
                    isUpcoming ? 'CONFIRMED' : 'COMPLETED',
                    style: const TextStyle(
                      color: AppTheme.background,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .7,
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
                  item.category,
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 13),
                _infoRow(
                  Icons.calendar_today_outlined,
                  _formatDate(booking.date),
                ),
                const SizedBox(height: 9),
                _infoRow(
                  Icons.access_time,
                  '${item.time} · ${item.duration}',
                ),
                const SizedBox(height: 9),
                _infoRow(
                  Icons.person_outline,
                  item.trainer,
                ),
                if (isUpcoming) ...[
                  const SizedBox(height: 17),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: OutlinedButton(
                      onPressed: () => _cancelBooking(booking),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(
                          color: AppTheme.surfaceLight,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text(
                        'Cancel booking',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.accent,
          size: 17,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppTheme.muted,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        foregroundColor: Colors.white,
        title: const Text(
          'My Bookings',
          style: TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: widget.bookingRepository,
        builder: (context, child) {
          final now = DateTime.now();

          final bookings = _showUpcoming
              ? widget.bookingRepository.getUpcomingBookings(now)
              : widget.bookingRepository.getPastBookings(now);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: _tabButton(
                        title: 'Upcoming',
                        selected: _showUpcoming,
                        onTap: () {
                          setState(() {
                            _showUpcoming = true;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _tabButton(
                        title: 'Past',
                        selected: !_showUpcoming,
                        onTap: () {
                          setState(() {
                            _showUpcoming = false;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: bookings.isEmpty
                    ? _emptyState(
                        title: _showUpcoming
                            ? 'No upcoming bookings'
                            : 'No past workouts yet',
                        description: _showUpcoming
                            ? 'Explore the schedule and book your next workout.'
                            : 'Your completed classes will appear here.',
                        icon: _showUpcoming
                            ? Icons.event_available_outlined
                            : Icons.history,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        itemCount: bookings.length,
                        itemBuilder: (context, index) {
                          return _bookingCard(bookings[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tabButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? AppTheme.accent : AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? AppTheme.background : Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
