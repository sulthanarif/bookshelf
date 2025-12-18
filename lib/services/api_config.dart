class ApiConfig {
  // For Android emulator, use 10.0.2.2 to access host machine's localhost
  // For iOS simulator, use localhost or 127.0.0.1
  // For physical device, use your computer's IP address (e.g., 192.168.x.x)

static const String _androidEmulatorBaseUrl = 'http://192.168.0.110:5000';
  static const String _iosSimulatorBaseUrl = 'http://localhost:5000';
  static const String _physicalDeviceBaseUrl = 'http://192.168.0.110:5000';

  // Automatically detect platform and return appropriate base URL
  static String get baseUrl {
    // You can implement platform detection here if needed
    // For now, return Android emulator URL as default
    return _androidEmulatorBaseUrl;
  }

  // Endpoints
  static const String usersEndpoint = '/users';
  static const String booksEndpoint = '/books';
  static const String booksSearchEndpoint = '/books/search';
  static const String authRegisterEndpoint = '/auth/register';
  static const String authLoginEndpoint = '/auth/login';
  static const String addressesEndpoint = '/addresses';
  static const String ordersEndpoint = '/orders';

  // Timeout durations
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Headers
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
