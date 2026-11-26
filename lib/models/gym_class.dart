class GymClass {
  const GymClass({
    required this.title,
    required this.trainer,
    required this.time,
    required this.duration,
    required this.spotsLeft,
    required this.category,
    required this.description,
    required this.capacity,
    required this.image,
    required this.weekdays,
  });

  final String title;
  final String trainer;
  final String time;
  final String duration;
  final String category;
  final String description;

  final int spotsLeft;
  final int capacity;

  final String image;

  // Days when this class takes place.
  // 1 = Monday, 7 = Sunday.
  final List<int> weekdays;
}
