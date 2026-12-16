class ApiConfig {
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
  // Use 'http://10.0.2.2:8000/api/v1' for Android emulator
  // Use 'http://192.168.x.x:8000/api/v1' for physical device
  // Use 'http://localhost:8000/api/v1' for web

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}

