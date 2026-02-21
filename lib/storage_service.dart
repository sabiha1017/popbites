// ignore_for_file: constant_identifier_names

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String SAVED_NEWS_KEY = 'saved_news';

  // News save చేయడం
  static Future<void> saveNews(String newsId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedNews = prefs.getStringList(SAVED_NEWS_KEY) ?? [];
    
    if (!savedNews.contains(newsId)) {
      savedNews.add(newsId);
      await prefs.setStringList(SAVED_NEWS_KEY, savedNews);
    }
  }

  // News unsave చేయడం
  static Future<void> unsaveNews(String newsId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedNews = prefs.getStringList(SAVED_NEWS_KEY) ?? [];
    
    savedNews.remove(newsId);
    await prefs.setStringList(SAVED_NEWS_KEY, savedNews);
  }

  // అన్ని saved news IDs get చేయడం
  static Future<List<String>> getSavedNewsIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(SAVED_NEWS_KEY) ?? [];
  }

  // ఒక news saved ఉందో లేదో check చేయడం
  static Future<bool> isNewsSaved(String newsId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedNews = prefs.getStringList(SAVED_NEWS_KEY) ?? [];
    return savedNews.contains(newsId);
  }

  // Toggle save/unsave
  static Future<bool> toggleSaveNews(String newsId) async {
    bool isSaved = await isNewsSaved(newsId);
    
    if (isSaved) {
      await unsaveNews(newsId);
      return false; // unsaved అయింది
    } else {
      await saveNews(newsId);
      return true; // saved అయింది
    }
  }
}