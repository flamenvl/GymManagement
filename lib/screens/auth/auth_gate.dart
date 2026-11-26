import 'package:flutter/material.dart';

import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../admin/admin_shell.dart';
import '../main_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: authService,
      builder: (context, child) {
        final user = authService.currentUser;

        if (user == null) {
          return LoginScreen(
            authService: authService,
          );
        }

        if (user.role == UserRole.admin) {
          return AdminShell(
            authService: authService,
          );
        }

        return MainShell(
          authService: authService,
        );
      },
    );
  }
}
