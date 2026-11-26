import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.surfaceLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppTheme.accent,
            size: 23,
          ),
          const SizedBox(height: 15),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(
              color: AppTheme.muted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _managementTile({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 5,
        ),
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: AppTheme.accent,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          description,
          style: const TextStyle(
            color: AppTheme.muted,
            fontSize: 10,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppTheme.muted,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature management will be added next.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GMS FITNESS',
                    style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 10,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Admin Dashboard',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: authService.logout,
                icon: const Icon(
                  Icons.logout,
                  color: AppTheme.accent,
                ),
                tooltip: 'Logout',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Welcome, ${user?.fullName ?? 'Administrator'}',
            style: const TextStyle(
              color: AppTheme.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppTheme.accent,
                  size: 30,
                ),
                SizedBox(height: 14),
                Text(
                  'Club overview',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Manage your gym operations from one place.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'OVERVIEW',
            style: TextStyle(
              color: AppTheme.muted,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.15,
            children: [
              _statCard(
                title: 'Members',
                value: '0',
                icon: Icons.people_outline,
                description: 'Registered members',
              ),
              _statCard(
                title: 'Trainers',
                value: '0',
                icon: Icons.fitness_center,
                description: 'Active trainers',
              ),
              _statCard(
                title: 'Classes',
                value: '0',
                icon: Icons.calendar_month,
                description: 'Available classes',
              ),
              _statCard(
                title: 'Bookings',
                value: '0',
                icon: Icons.event_available_outlined,
                description: 'Upcoming bookings',
              ),
            ],
          ),
          const SizedBox(height: 27),
          const Text(
            'MANAGEMENT',
            style: TextStyle(
              color: AppTheme.muted,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          _managementTile(
            icon: Icons.people_outline,
            title: 'Manage Members',
            description: 'View and manage gym members',
            onTap: () => _showComingSoon(context, 'Members'),
          ),
          _managementTile(
            icon: Icons.sports,
            title: 'Manage Trainers',
            description: 'Manage trainers and their profiles',
            onTap: () => _showComingSoon(context, 'Trainers'),
          ),
          _managementTile(
            icon: Icons.calendar_month_outlined,
            title: 'Manage Classes',
            description: 'Create and edit group workouts',
            onTap: () => _showComingSoon(context, 'Classes'),
          ),
          _managementTile(
            icon: Icons.card_membership,
            title: 'Manage Memberships',
            description: 'Manage plans and payments',
            onTap: () => _showComingSoon(context, 'Memberships'),
          ),
          _managementTile(
            icon: Icons.event_available_outlined,
            title: 'Manage Bookings',
            description: 'View and manage class reservations',
            onTap: () => _showComingSoon(context, 'Bookings'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
