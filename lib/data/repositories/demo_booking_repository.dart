import 'package:flutter/foundation.dart';

import '../../models/class_booking.dart';
import '../../models/gym_class.dart';

class DemoBookingRepository extends ChangeNotifier {
  final List<ClassBooking> _bookings = [];

  List<ClassBooking> get bookings => List.unmodifiable(_bookings);

  bool isBooked(GymClass item, DateTime date) {
    final booking = ClassBooking(item: item, date: date);

    return _bookings.any((entry) => entry.id == booking.id);
  }

  bool book(GymClass item, DateTime date) {
    if (isBooked(item, date)) {
      return false;
    }

    if (item.spotsLeft <= 0) {
      return false;
    }

    _bookings.add(
      ClassBooking(
        item: item,
        date: DateTime(date.year, date.month, date.day),
      ),
    );

    notifyListeners();
    return true;
  }

  void cancel(ClassBooking booking) {
    _bookings.removeWhere(
      (entry) => entry.id == booking.id,
    );

    notifyListeners();
  }

  List<ClassBooking> getUpcomingBookings(DateTime now) {
    final result = _bookings
        .where((booking) => booking.startDateTime.isAfter(now))
        .toList();

    result.sort(
      (a, b) => a.startDateTime.compareTo(b.startDateTime),
    );

    return result;
  }

  List<ClassBooking> getPastBookings(DateTime now) {
    final result = _bookings
        .where(
          (booking) => !booking.startDateTime.isAfter(now),
        )
        .toList();

    result.sort(
      (a, b) => b.startDateTime.compareTo(a.startDateTime),
    );

    return result;
  }
}
