import 'package:flutter/material.dart';

import '../models/user.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  final AppUser user;
  final VoidCallback onLogout;

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out'),
        content: const Text(
          'Are you sure you want to log out?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Log out',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Profile',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 26),
          const Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: AppTheme.surfaceLight,
              child: Icon(
                Icons.person,
                color: AppTheme.accent,
                size: 42,
              ),
            ),
          ),
          const SizedBox(height: 13),
          Center(
            child: Text(
              user.fullName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              user.email,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 27),
          _row(
            Icons.person_outline,
            'Personal information',
          ),
          _row(
            Icons.phone_outlined,
            user.phoneNumber.isEmpty
                ? 'Phone number not provided'
                : user.phoneNumber,
          ),
          _row(
            Icons.history,
            'Visit history',
          ),
          _row(
            Icons.notifications_outlined,
            'Notifications',
          ),
          _row(
            Icons.settings_outlined,
            'Settings',
          ),
          _row(
            Icons.help_outline,
            'Help & support',
          ),
          _row(
            Icons.logout,
            'Log out',
            danger: true,
            onTap: () => _confirmLogout(context),
          ),
          const SizedBox(height: 17),
          const Center(
            child: Text(
              'GMS FITNESS · VERSION 1.0.0',
              style: TextStyle(
                color: AppTheme.muted,
                fontSize: 9,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _row(
    IconData icon,
    String title, {
    bool danger = false,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: danger ? Colors.redAccent : AppTheme.accent,
                  size: 20,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: danger ? Colors.redAccent : Colors.white,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppTheme.muted,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
