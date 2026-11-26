import '../models/gym_class.dart';

const demoClasses = <GymClass>[
  GymClass(
    title: 'Strength & Conditioning',
    trainer: 'Alex Morgan',
    time: '09:30',
    duration: '50 min',
    spotsLeft: 4,
    capacity: 16,
    category: 'STRENGTH',
    description: 'Build strength, improve endurance and develop '
        'overall fitness through a combination of resistance '
        'exercises and functional movements. Suitable for '
        'members who want a challenging full-body workout.',
    image: 'assets/images/classes/strength.png',
    weekdays: [1, 4],
  ),
  GymClass(
    title: 'HIIT Burn',
    trainer: 'Laura Smith',
    time: '12:00',
    duration: '45 min',
    spotsLeft: 7,
    capacity: 18,
    category: 'HIIT',
    description: 'A high-intensity interval training session combining '
        'short bursts of intense exercise with recovery periods. '
        'Improve cardiovascular fitness, stamina and strength.',
    image: 'assets/images/classes/hiit.jpg',
    weekdays: [2, 5],
  ),
  GymClass(
    title: 'Yoga Flow',
    trainer: 'Emma Wilson',
    time: '18:30',
    duration: '60 min',
    spotsLeft: 2,
    capacity: 12,
    category: 'WELLNESS',
    description: 'A relaxing yoga session focused on flexibility, '
        'balance, breathing and mindful movement. Suitable '
        'for members who want to improve mobility and recover.',
    image: 'assets/images/classes/yoga.jpg',
    weekdays: [3, 6],
  ),
  GymClass(
    title: 'Indoor Cycling',
    trainer: 'Daniel Brown',
    time: '19:30',
    duration: '45 min',
    spotsLeft: 6,
    capacity: 20,
    category: 'CARDIO',
    description: 'An energetic indoor cycling workout designed to '
        'improve cardiovascular endurance and lower-body '
        'strength. Enjoy an instructor-led cycling session '
        'with different levels of intensity.',
    image: 'assets/images/classes/cycling.jpg',
    weekdays: [1, 3, 5],
  ),
];
