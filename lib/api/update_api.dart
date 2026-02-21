// lib/api/update_api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class UpdateProfileService {
  static const String baseUrl =
      "https://popbites.in/api/update_userprofile_api.php";

  /// ✅ Update user profile
  static Future<Map<String, dynamic>> updateUser({
    required String email,
    required String fullname,
    required String username,
    required String phone,
  }) async {
    try {
      final Uri url = Uri.parse(
        "$baseUrl?email=${Uri.encodeComponent(email)}"
        "&fullname=${Uri.encodeComponent(fullname)}"
        "&username=${Uri.encodeComponent(username)}"
        "&phone=${Uri.encodeComponent(phone)}",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map<String, dynamic> && data['status'] == 'success') {
          return {
            'success': true,
            'message': data['message'] ?? 'Profile updated successfully',
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Failed to update profile',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
