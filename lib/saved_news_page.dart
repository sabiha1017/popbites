import 'dart:convert';
import 'package:http/http.dart' as http;

class SavedNewsService {
  // ✅ Fix: Use Map<String, dynamic> instead of Map<String, String>
  static Future<List<Map<String, dynamic>>> fetchSavedNews(int userId) async {
    final response = await http.post(
      Uri.parse('https://.in/api/saved_news.php'),
      body: {'user_id': userId.toString()},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body)['data'];
      return data
          .map((item) => {
                'id': item['id'].toString(),
                'title': item['title'] ?? '',
                'description': item['description'] ?? '',
                'image': item['image'] ?? '',
              })
          .toList();
    } else {
      throw Exception('Failed to load saved news');
    }
  }

  // Keep as is – works fine
  static Future<bool> removeSavedNews(String newsId, int userId) async {
    final response = await http.post(
      Uri.parse('https://popbites.in/api/remove_saved_news.php'),
      body: {
        'news_id': newsId,
        'user_id': userId.toString(),
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['status'] == 'success';
    } else {
      return false;
    }
  }
}
