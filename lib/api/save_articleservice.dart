import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class SaveArticleService {
  static Future<bool> saveArticle(Map<String, dynamic> articleData) async {
    final String apiUrl = 'https://popbites.in/api/save_post.php';

    final int? newsId = int.tryParse(articleData['news_id']?.toString() ?? '');
    final int? userId = int.tryParse(articleData['user_id']?.toString() ?? '');

    if (newsId == null || userId == null) {
      log("Error: news_id or user_id is not a valid integer for saving article.");
      return false;
    }

    try {
      final Uri url = Uri.parse('$apiUrl?news_id=$newsId&userid=$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == true) {
          log("Article saved successfully: ${jsonResponse['message']}");
          return true;
        } else {
          log("Failed to save article from API: ${jsonResponse['message']}");
          return false;
        }
      } else {
        log("Failed to save article. HTTP Status Code: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      log("Error saving article: $e");
      return false;
    }
  }
}
