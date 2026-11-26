import 'package:flutter/material.dart';
import '../models/gym_class.dart';
import '../theme/app_theme.dart';

class ClassCard extends StatelessWidget {
  const ClassCard({
    super.key,
    required this.item,
    this.onBook,
    this.onTap,
    this.isBooked = false,
  });

  final GymClass item;
  final VoidCallback? onBook;
  final VoidCallback? onTap;
  final bool isBooked;

  @override
  Widget build(BuildContext context) {
    final noSpots = item.spotsLeft <= 0 && !isBooked;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(19),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    item.image,
                    width: 54,
                    height: 54,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 54,
                        height: 54,
                        color: AppTheme.surfaceLight,
                        child: const Icon(
                          Icons.fitness_center,
                          color: AppTheme.accent,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.category,
                        style: const TextStyle(
                          color: AppTheme.accent,
                          fontSize: 9,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.time} · ${item.duration} · ${item.trainer}',
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isBooked
                            ? 'You are booked'
                            : noSpots
                                ? 'Fully booked'
                                : '${item.spotsLeft} spots left',
                        style: TextStyle(
                          color: isBooked ? AppTheme.accent : AppTheme.muted,
                          fontSize: 10,
                          fontWeight:
                              isBooked ? FontWeight.w800 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: onBook,
                  style: IconButton.styleFrom(
                    backgroundColor:
                        isBooked ? AppTheme.surfaceLight : AppTheme.accent,
                    foregroundColor:
                        isBooked ? AppTheme.accent : AppTheme.background,
                  ),
                  icon: Icon(
                    isBooked ? Icons.check : Icons.add,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
