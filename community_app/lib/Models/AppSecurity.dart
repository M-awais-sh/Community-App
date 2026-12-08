import 'package:shared_preferences/shared_preferences.dart';

class AppSecurity {
  static const String _key = 'app_pin';

  // The saved PIN. Null means no PIN has been created yet.
  static String? pin;

  static bool get hasPin => pin != null;

  // Load the saved PIN when the app starts
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    pin = prefs.getString(_key);
  }

  // Save a new PIN
  static Future<void> savePin(String newPin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, newPin);
    pin = newPin;
  }

    // Delete the saved PIN
  static Future<void> removePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    pin = null;
  }
}