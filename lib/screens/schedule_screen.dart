import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../data/repositories/demo_booking_repository.dart';
import '../models/gym_class.dart';
import '../theme/app_theme.dart';
import '../widgets/class_card.dart';
import 'class_details_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({
    super.key,
    required this.bookingRepository,
  });

  final DemoBookingRepository bookingRepository;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _selectedDate;

  String _selectedCategory = 'ALL';

  final List<String> _categories = [
    'ALL',
    'STRENGTH',
    'HIIT',
    'WELLNESS',
    'CARDIO',
  ];

  List<GymClass> get _filteredClasses {
    return demoClasses.where((item) {
      final matchesCategory = _selectedCategory == 'ALL' ||
          item.category.toUpperCase() == _selectedCategory;

      final matchesDay = item.weekdays.contains(_selectedDate.weekday);

      return matchesCategory && matchesDay;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  void _openClassDetails(GymClass item) {
    final selectedDate = _selectedDate;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClassDetailsScreen(
          item: item,
          isBooked: widget.bookingRepository.isBooked(
            item,
            selectedDate,
          ),
          onBookingChanged: () {
            final isBooked = widget.bookingRepository.isBooked(
              item,
              selectedDate,
            );

            if (isBooked) {
              final matchingBookings = widget.bookingRepository.bookings
                  .where((entry) =>
                      entry.id ==
                      '${item.title}_${item.time}_${item.trainer}_'
                          '${selectedDate.year}-${selectedDate.month}-${selectedDate.day}')
                  .toList();

              if (matchingBookings.isNotEmpty) {
                widget.bookingRepository.cancel(matchingBookings.first);
              }
            } else {
              widget.bookingRepository.book(item, selectedDate);
            }
          },
        ),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  DateTime _dateForDay(int offset) {
    final today = DateTime.now();

    final monday = today.subtract(
      Duration(days: today.weekday - 1),
    );

    return DateTime(
      monday.year,
      monday.month,
      monday.day + offset,
    );
  }

  String _weekday(int weekday) {
    const days = [
      'MON',
      'TUE',
      'WED',
      'THU',
      'FRI',
      'SAT',
      'SUN',
    ];

    return days[weekday - 1];
  }

  String _month(int month) {
    const months = [
      'JANUARY',
      'FEBRUARY',
      'MARCH',
      'APRIL',
      'MAY',
      'JUNE',
      'JULY',
      'AUGUST',
      'SEPTEMBER',
      'OCTOBER',
      'NOVEMBER',
      'DECEMBER',
    ];

    return months[month - 1];
  }

  Widget _buildCategoryFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          final isSelected = _selectedCategory == category;

          final label = category == 'ALL'
              ? 'All'
              : category[0] + category.substring(1).toLowerCase();

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              backgroundColor: AppTheme.surface,
              selectedColor: AppTheme.accent,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.background : Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? AppTheme.accent : AppTheme.surfaceLight,
                ),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabel = '${_weekday(_selectedDate.weekday)}, '
        '${_month(_selectedDate.month)} ${_selectedDate.day}';

    return AnimatedBuilder(
      animation: widget.bookingRepository,
      builder: (context, child) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Schedule',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Find your next group workout.',
                style: TextStyle(color: AppTheme.muted),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 73,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    final date = _dateForDay(index);

                    final isSelected = date.year == _selectedDate.year &&
                        date.month == _selectedDate.month &&
                        date.day == _selectedDate.day;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDate = date;
                        });
                      },
                      child: _Day(
                        _weekday(date.weekday),
                        '${date.day}',
                        selected: isSelected,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              _buildCategoryFilters(),
              const SizedBox(height: 22),
              Text(
                selectedLabel,
                style: const TextStyle(
                  color: AppTheme.accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 13),
              if (_filteredClasses.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 35),
                  child: Center(
                    child: Text(
                      'No classes available in this category.',
                      style: TextStyle(
                        color: AppTheme.muted,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                ..._filteredClasses.map(
                  (item) => ClassCard(
                    item: item,
                    isBooked: widget.bookingRepository.isBooked(
                      item,
                      _selectedDate,
                    ),
                    onTap: () => _openClassDetails(item),
                    onBook: () => _openClassDetails(item),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(
    this.day,
    this.date, {
    this.selected = false,
  });

  final String day;
  final String date;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      margin: const EdgeInsets.only(right: 9),
      decoration: BoxDecoration(
        color: selected ? AppTheme.accent : AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            style: TextStyle(
              color: selected ? AppTheme.background : AppTheme.muted,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            date,
            style: TextStyle(
              color: selected ? AppTheme.background : Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
