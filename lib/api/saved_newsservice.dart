import 'dart:convert';
import 'package:http/http.dart' as http;

class SavedNewsService {
  static Future<List<Map<String, String>>> fetchSavedNews(int userId) async {
    final Uri url = Uri.parse(
        'https://popbites.in/api/view_savedpost_api.php?userid=$userId');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (jsonResponse['status'] == true) {
        final List<dynamic> data = jsonResponse['data'];

        return data.map<Map<String, String>>((item) {
          return {
            "title": item['title']?.toString() ?? '',
            "description": item['content']?.toString() ?? '',
            "image": item['image_url']?.toString() ?? '',
          };
        }).toList();
      } else {
        return [];
      }
    } else {
      throw Exception('Failed to load saved news');
    }
  }
}
