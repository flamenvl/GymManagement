import 'package:flutter/material.dart';

import 'screens/auth/auth_gate.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

class GymManagementApp extends StatefulWidget {
  const GymManagementApp({super.key});

  @override
  State<GymManagementApp> createState() => _GymManagementAppState();
}

class _GymManagementAppState extends State<GymManagementApp> {
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = AuthService();
  }

  @override
  void dispose() {
    _authService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GMS Fitness',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: AuthGate(
        authService: _authService,
      ),
    );
  }
}
