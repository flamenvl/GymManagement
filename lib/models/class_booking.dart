import '../models/gym_class.dart';

class ClassBooking {
  const ClassBooking({
    required this.item,
    required this.date,
  });

  final GymClass item;
  final DateTime date;

  String get id => '${item.title}_${item.time}_${item.trainer}_'
      '${date.year}-${date.month}-${date.day}';

  DateTime get startDateTime {
    final parts = item.time.split(':');

    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
}
