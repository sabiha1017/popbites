import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class NewsArticle {
  final String title;
  final String description;
  final String url;

  NewsArticle({
    required this.title,
    required this.description,
    required this.url,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] ?? 'No Title',
      description: json['description'] ?? 'No Description',
      url: json['url'] ?? '',
    );
  }
}

Future<List<NewsArticle>> fetchNews() async {
  const String apiUrl =
      'https://popbites.in/api/search_news.php?category=politics';

  try {
    final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['data'];
      return data.map((json) => NewsArticle.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load news');
    }
  } catch (e) {
    log('Error: $e');
    throw Exception('Error fetching data');
  }
}

void main() async {
  try {
    List<NewsArticle> articles = await fetchNews();
    log('Fetched ${articles.length} articles:');
    for (var article in articles) {
      log('Title: ${article.title}');
      log('Description: ${article.description}');
      log('URL: ${article.url}');
      log('------------------------------');
    }
  } catch (e) {
    log('Error: $e');
  }
}
