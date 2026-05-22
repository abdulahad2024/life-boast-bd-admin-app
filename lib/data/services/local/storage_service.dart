import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = "admin_token";

  // টোকেন সেভ করা
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // টোকেন পড়া
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // টোকেন মুছে ফেলা (Logout এর জন্য)
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}