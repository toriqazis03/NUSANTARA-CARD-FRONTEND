class AppConstants {
  // App Info
  static const String appName = 'NCS Warehouse Mobile';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  // static const String baseUrl = 'http://localhost:8000/api'; // Development Server
  static const String baseUrl = 'https://nusantaracs.my.id/api';
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  static const int sendTimeout = 30000; // 30 seconds
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String firstLaunchKey = 'first_launch';
  static const String themeKey = 'app_theme';
  
  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String refreshEndpoint = '/auth/refresh';
  static const String logoutEndpoint = '/auth/logout';
  static const String profileEndpoint = '/auth/me';
  static const String updateProfileEndpoint = '/auth/update-profile';
  static const String changePasswordEndpoint = '/auth/change-password';
  
  // Analytics Endpoints
  static const String dashboardAnalyticsEndpoint = '/analytics/dashboard';
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultBorderRadius = 12.0;
  static const double smallBorderRadius = 8.0;
  static const double largeBorderRadius = 16.0;
  
  // Animation Duration
  static const Duration shortAnimation = Duration(milliseconds: 150);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Splash Screen
  static const Duration splashDuration = Duration(seconds: 3);
  
  // Session Management
  static const Duration tokenExpiryCheckInterval = Duration(minutes: 5);
  static const Duration sessionWarningTime = Duration(minutes: 2);
}

class AppStrings {
  // Common
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String confirm = 'Confirm';
  static const String error = 'Error';
  static const String warning = 'Warning';
  static const String info = 'Info';
  static const String success = 'Success';
  static const String loading = 'Loading...';
  static const String retry = 'Retry';
  static const String noData = 'No Data Available';
  static const String noInternetConnection = 'No Internet Connection';
  
  // Authentication
  static const String login = 'Login';
  static const String logout = 'Logout';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String rememberMe = 'Remember Me';
  static const String loginSuccess = 'Login Successful';
  static const String loginFailed = 'Login Failed';
  static const String invalidCredentials = 'Invalid email or password';
  static const String sessionExpired = 'Session Expired';
  static const String sessionExpiredMessage = 'Your session has expired. Please login again.';
  
  // Validation Messages
  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordTooShort = 'Password must be at least 6 characters';
  static const String passwordTooLong = 'Password must be less than 20 characters';
  
  // Network Errors
  static const String networkError = 'Network Error';
  static const String serverError = 'Server Error';
  static const String timeoutError = 'Request Timeout';
  static const String unknownError = 'Unknown Error Occurred';
  
  // App Specific
  static const String welcome = 'Welcome to NCS Warehouse';
  static const String warehouseManagement = 'Warehouse Management System';
  static const String scanQrCode = 'Scan QR Code';
  static const String inventory = 'Inventory';
  static const String profile = 'Profile';
  static const String settings = 'Settings';
}

class AppAssets {
  // Images
  static const String logo = 'assets/img/logo.png';
  static const String logoSvg = 'assets/img/logo.svg';
  static const String backgroundPattern = 'assets/img/background_pattern.png';
  
  // Icons
  static const String scanIcon = 'assets/icons/scan.svg';
  static const String inventoryIcon = 'assets/icons/inventory.svg';
  static const String profileIcon = 'assets/icons/profile.svg';
  static const String settingsIcon = 'assets/icons/settings.svg';
  
  // Animations
  static const String loadingAnimation = 'assets/animations/loading.json';
  static const String successAnimation = 'assets/animations/success.json';
  static const String errorAnimation = 'assets/animations/error.json';
}