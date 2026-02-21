import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer'; // For logging

class UserService {
  static Future<bool> loginUser(String email, String password) async {
    final url = Uri.parse('https://popbites.in/api/login_api.php');

    try {
      final response = await http.post(
        url,
        body: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          final user = data['data'][0];
          final prefs = await SharedPreferences.getInstance();

          await prefs.setString('user_id', user['user_id'].toString());
          await prefs.setString('user_email', user['email'] ?? '');
          await prefs.setString(
            'user_name',
            (user['fullname'] != null && user['fullname'].toString().isNotEmpty)
                ? user['fullname']
                : user['username'] ?? '',
          );
          await prefs.setString('user_phone', user['phone'] ?? '');

          return true;
        } else {
          log('Login failed: ${data['message']}'); // <-- replaced print
          return false;
        }
      } else {
        log('Server error: ${response.statusCode}'); // <-- replaced print
        return false;
      }
    } catch (e) {
      log('Login exception: $e'); // <-- replaced print
      return false;
    }
  }
}
