import 'dart:convert';
import 'package:http/http.dart' as http;

class DeleteProfileService {
  static const String baseUrl =
      "https://popbites.in/api/delete_profile_api.php";

  static Future<Map<String, dynamic>> deleteUserProfile({
    required String userId,
  }) async {
    try {
      final Uri url = Uri.parse(
        "$baseUrl?user_id=${Uri.encodeComponent(userId)}",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is Map<String, dynamic>) {
          if (data['status'] == 'success') {
            return {
              'success': true,
              'message': data['message'] ?? 'Profile deleted successfully',
            };
          } else {
            return {
              'success': false,
              'message':
                  data['message'] ??
                  'Failed to delete profile. Please try again.',
            };
          }
        } else {
          return {
            'success': false,
            'message': 'Unexpected server response format',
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
