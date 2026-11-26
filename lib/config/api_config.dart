class ApiConfig {
  // Android Emulator: адрес Windows-компьютера с точки зрения эмулятора.
  static const String baseUrl = 'http://10.0.2.2:18080';

  static const String registerEndpoint = '/api/auth/register';
  static const String loginEndpoint = '/api/auth/login';

  static const String healthEndpoint = '/api/health';
}
