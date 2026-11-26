import 'package:flutter/foundation.dart';

import '../models/user.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  AppUser? _currentUser;
  String? _accessToken;

  AppUser? get currentUser => _currentUser;
  String? get accessToken => _accessToken;

  bool get isAuthenticated => _currentUser != null;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.login(
      email: email,
      password: password,
    );

    _setAuthenticatedUser(response);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final response = await _apiService.register(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    );

    _setAuthenticatedUser(response);
  }

  void _setAuthenticatedUser(
    Map<String, dynamic> response,
  ) {
    final userData = response['user'];

    if (userData is! Map<String, dynamic>) {
      throw Exception('Server did not return user information.');
    }

    final token = response['token'];

    if (token is! String || token.isEmpty) {
      throw Exception('Server did not return an access token.');
    }

    final roleString = userData['role']?.toString();

    final role = roleString == 'admin' ? UserRole.admin : UserRole.member;

    _currentUser = AppUser(
      id: userData['id'].toString(),
      fullName: userData['fullName'].toString(),
      email: userData['email'].toString(),
      phoneNumber: userData['phoneNumber']?.toString() ?? '',
      role: role,
    );

    _accessToken = token;

    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    throw Exception(
      'Password recovery is not connected to the backend yet.',
    );
  }

  void logout() {
    _currentUser = null;
    _accessToken = null;

    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
