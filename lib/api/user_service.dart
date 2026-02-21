import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer'; // For logging
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static Future<bool> loginUser(String email, String password) async {
    final url = Uri.parse(
      'https://popbites.in/api/login_api.php?email=$email&password=$password',
    );

    try {
      final response = await http.get(url);

      log('Login API response status: ${response.statusCode}');
      log('Login API response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success') {
          final user = jsonResponse['data'][0];
          final prefs = await SharedPreferences.getInstance();

          // Save user_id
          await prefs.setString('user_id', user['user_id'].toString());

          // Save name using fallback (fullname or username)
          await prefs.setString(
            'user_name',
            user['fullname'] != null &&
                    user['fullname'].toString().trim().isNotEmpty
                ? user['fullname']
                : user['username'],
          );

          // Save other details
          await prefs.setString('user_email', user['email'] ?? '');
          await prefs.setString('user_phone', user['phone'] ?? '');

          return true;
        } else {
          log('Login failed: ${jsonResponse['message']}');
          return false;
        }
      } else {
        log('Server error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      log('Login error: $e');
      return false;
    }
  }
}
