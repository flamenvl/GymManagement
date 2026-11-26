import 'package:flutter/material.dart';

import '../data/repositories/demo_booking_repository.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'schedule_screen.dart';
import 'membership_screen.dart';
import 'profile_screen.dart';
import 'my_bookings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  late final DemoBookingRepository bookingRepository;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    bookingRepository = DemoBookingRepository();

    final user = widget.authService.currentUser!;

    pages = [
      HomeScreen(
        onNavigate: _navigateTo,
        onOpenBookings: _openBookings,
        bookingRepository: bookingRepository,
        userName: user.fullName,
      ),
      ScheduleScreen(
        bookingRepository: bookingRepository,
      ),
      const MembershipScreen(),
      ProfileScreen(
        user: user,
        onLogout: _logout,
      ),
    ];
  }

  void _navigateTo(int value) {
    if (value < 0 || value >= pages.length) return;

    setState(() {
      index = value;
    });
  }

  void _openBookings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyBookingsScreen(
          bookingRepository: bookingRepository,
        ),
      ),
    );
  }

  void _logout() {
    widget.authService.logout();
  }

  @override
  void dispose() {
    bookingRepository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _navigateTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.workspace_premium_outlined),
            selectedIcon: Icon(Icons.workspace_premium),
            label: 'Membership',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
