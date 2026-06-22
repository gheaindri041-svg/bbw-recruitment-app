import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final result = await ApiService.post('/auth/login', {
      'email': email,
      'password': password,
    });
    if (result['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', result['token'] ?? '');
      await prefs.setString('user_role', result['user']['role'] ?? '');
      await prefs.setInt('user_id', result['user']['id'] ?? 0);
      await prefs.setString('user_name', result['user']['nama'] ?? '');
      await prefs.setString('user_email', result['user']['email'] ?? '');
    }
    return result;
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    return await ApiService.post('/auth/register', data);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') != null &&
        prefs.getString('auth_token')!.isNotEmpty;
  }

  static Future<String> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role') ?? '';
  }

  static Future<Map<String, dynamic>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getInt('user_id') ?? 0,
      'nama': prefs.getString('user_name') ?? '',
      'email': prefs.getString('user_email') ?? '',
      'role': prefs.getString('user_role') ?? '',
    };
  }
}
