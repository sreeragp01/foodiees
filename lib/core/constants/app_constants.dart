class AppConstants {
  AppConstants._();

  static const String appName = 'Foody';
  static const String baseUrl = 'https://free-food-menus-api-two.vercel.app';

  // Storage keys
  static const String tokenKey       = 'auth_token';
  static const String userKey        = 'user_data';
  static const String onboardingKey  = 'onboarding_done';
  static const String localeKey      = 'app_locale';
  static const String cartKey        = 'cart_items';
  static const String wishlistKey    = 'wishlist_items';
  static const String themeKey       = 'theme_mode';
  static const String addressKey     = 'saved_address';

  // Durations
  static const Duration splashDuration   = Duration(seconds: 4);
  static const Duration shortAnim        = Duration(milliseconds: 300);
  static const Duration mediumAnim       = Duration(milliseconds: 500);
  static const Duration longAnim         = Duration(milliseconds: 800);

  // Demo credentials (token-based auth simulation)
  static const String demoEmail    = 'user@foody.com';
  static const String demoPassword = 'foody123';
  static const String demoToken    = 'foody_demo_token_2024';

  // Supported locales
  static const List<String> supportedLanguages = ['en', 'hi', 'ar'];
}
