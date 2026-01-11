class AppConstants {
  // App Info
  static const String appName = 'Food Ninja';
  static const String appVersion = '1.0.0';

  // Business Logic
  static const double deliveryFee = 2.0;
  static const String currencySymbol = '\$';

  // Support
  static const String supportEmail = 'support@foodninja.com';
  static const String supportUrl = 'https://foodninja.com/support';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxNoteLength = 200;

  // Pagination
  static const int itemsPerPage = 20;

  // Timeouts
  static const Duration requestTimeout = Duration(seconds: 30);

  // Storage Keys
  static const String themeKey = 'theme_mode';
  static const String cartKey = 'cart_data';
  static const String onboardingKey = 'onboarding_complete';
}
