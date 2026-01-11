import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Theme
  static Future<void> saveThemeMode(bool isDark) async {
    await _prefs.setBool('theme_dark', isDark);
  }

  static bool getThemeMode() {
    return _prefs.getBool('theme_dark') ?? false;
  }

  // Cart
  static Future<void> saveCart(String cartJson) async {
    await _prefs.setString('cart_data', cartJson);
  }

  static String? getCart() {
    return _prefs.getString('cart_data');
  }

  static Future<void> clearCart() async {
    await _prefs.remove('cart_data');
  }

  // Onboarding
  static Future<void> setOnboardingComplete() async {
    await _prefs.setBool('onboarding_complete', true);
  }

  static bool isOnboardingComplete() {
    return _prefs.getBool('onboarding_complete') ?? false;
  }

  // Generic
  static Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  static String? getString(String key) {
    return _prefs.getString(key);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  static bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  static Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  static Future<void> clear() async {
    await _prefs.clear();
  }
}
