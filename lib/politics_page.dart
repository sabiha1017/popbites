// ignore_for_file: deprecated_member_use

// ignore: duplicate_ignore
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'reporter_info.dart';

class PoliticsPage extends StatefulWidget {
  final String userId;

  const PoliticsPage({super.key, required this.userId});

  @override
  PoliticsPageState createState() => PoliticsPageState();
}

class PoliticsPageState extends State<PoliticsPage> {
  List<dynamic> _newsArticles = [];
  bool _isLoading = true;

  Map<String, int> _likeCounts = {};
  Map<String, int> _dislikeCounts = {};
  Map<String, bool> _likedArticles = {};
  Map<String, bool> _dislikedArticles = {};
  Set<String> _savedArticles = {};

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _fetchPoliticsNews();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final likeCountsJson = prefs.getString('${widget.userId}_like_counts') ?? '{}';
    _likeCounts = Map<String, int>.from(json.decode(likeCountsJson));

    final dislikeCountsJson = prefs.getString('${widget.userId}_dislike_counts') ?? '{}';
    _dislikeCounts = Map<String, int>.from(json.decode(dislikeCountsJson));

    final likedJson = prefs.getString('${widget.userId}_liked_articles') ?? '{}';
    _likedArticles = Map<String, bool>.from(json.decode(likedJson));

    final dislikedJson = prefs.getString('${widget.userId}_disliked_articles') ?? '{}';
    _dislikedArticles = Map<String, bool>.from(json.decode(dislikedJson));

    // Load saved articles from the same key as profile_page
    final String savedKey = 'saved_news_${widget.userId}';
    final String? savedNewsJson = prefs.getString(savedKey);
    
    if (savedNewsJson != null && savedNewsJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = json.decode(savedNewsJson);
        _savedArticles = decoded
            .map((e) => e['id']?.toString() ?? '')
            .where((id) => id.isNotEmpty)
            .toSet();
      } catch (e) {
        debugPrint('Error loading saved articles: $e');
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('${widget.userId}_like_counts', json.encode(_likeCounts));
    await prefs.setString('${widget.userId}_dislike_counts', json.encode(_dislikeCounts));
    await prefs.setString('${widget.userId}_liked_articles', json.encode(_likedArticles));
    await prefs.setString('${widget.userId}_disliked_articles', json.encode(_dislikedArticles));
  }

  String _getArticleId(Map<String, dynamic> article) {
    return article['id']?.toString() ?? article['title'] ?? '';
  }

  Future<void> _fetchPoliticsNews() async {
    final url = 'https://popbites.in/api/cat_api.php?cid=1';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null) {
          setState(() {
            _newsArticles = data['data'];
            _isLoading = false;
          });
        } else {
          throw Exception('No articles found in response');
        }
      } else {
        throw Exception('Failed to load news');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error: $e');
    }
  }

  void _handleLike(Map<String, dynamic> article) {
    final articleId = _getArticleId(article);

    setState(() {
      if (_likedArticles[articleId] == true) {
        _likedArticles[articleId] = false;
        _likeCounts[articleId] = (_likeCounts[articleId] ?? 1) - 1;
      } else {
        _likedArticles[articleId] = true;
        _likeCounts[articleId] = (_likeCounts[articleId] ?? 0) + 1;

        if (_dislikedArticles[articleId] == true) {
          _dislikedArticles[articleId] = false;
          _dislikeCounts[articleId] = (_dislikeCounts[articleId] ?? 1) - 1;
        }
      }
    });

    _savePreferences();
  }

  void _handleDislike(Map<String, dynamic> article) {
    final articleId = _getArticleId(article);

    setState(() {
      if (_dislikedArticles[articleId] == true) {
        _dislikedArticles[articleId] = false;
        _dislikeCounts[articleId] = (_dislikeCounts[articleId] ?? 1) - 1;
      } else {
        _dislikedArticles[articleId] = true;
        _dislikeCounts[articleId] = (_dislikeCounts[articleId] ?? 0) + 1;

        if (_likedArticles[articleId] == true) {
          _likedArticles[articleId] = false;
          _likeCounts[articleId] = (_likeCounts[articleId] ?? 1) - 1;
        }
      }
    });

    _savePreferences();
  }

  void _handleSave(Map<String, dynamic> article) async {
    final articleId = _getArticleId(article);
    final prefs = await SharedPreferences.getInstance();
    final String key = 'saved_news_${widget.userId}';
    final String? savedNewsJson = prefs.getString(key);
    
    List<Map<String, dynamic>> savedArticlesList = [];
    
    if (savedNewsJson != null && savedNewsJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = json.decode(savedNewsJson);
        savedArticlesList = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
      } catch (e) {
        debugPrint('Error loading saved articles: $e');
      }
    }

    if (_savedArticles.contains(articleId)) {
      // UNSAVE - Remove from list
      _savedArticles.remove(articleId);
      savedArticlesList.removeWhere((item) => item['id']?.toString() == articleId);
      await prefs.setString(key, json.encode(savedArticlesList));

      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Article removed from saved'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else {
      // SAVE - Add to list
      _savedArticles.add(articleId);
      
      final articleData = {
        'id': article['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        'title': article['title'] ?? 'No Title',
        'description': article['description'] ?? 'No Description',
        'image_url': article['image_url'] ?? '',
      };
      
      bool alreadyExists = savedArticlesList.any((item) => 
          item['id']?.toString() == articleId);
      
      if (!alreadyExists) {
        savedArticlesList.add(articleData);
        await prefs.setString(key, json.encode(savedArticlesList));
      }

      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Article saved'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  void _handleShare(Map<String, dynamic> article) {
    final title = article['title'] ?? 'Check out this article';
    final description = article['description'] ?? '';
    final imageUrl = article['image_url'] ?? '';

    final shareText = '*$title*\n\n$description\n\n🔗 Read more on PopBites${imageUrl.isNotEmpty ? '\n📷 $imageUrl' : ''}';

    Share.share(shareText, subject: title);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Politics News'),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.black,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _newsArticles.isEmpty
              ? const Center(
                  child: Text(
                    'No articles available',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: PageView.builder(
                    itemCount: _newsArticles.length,
                    itemBuilder: (ctx, index) {
                      final article = _newsArticles[index];
                      final title = article['title'] ?? 'No title available';
                      final description =
                          article['description'] ?? 'No description available';
                      final imageUrl = article['image_url'] ?? '';
                      final createdDate = article['created_date'] ?? '';
                      final articleId = _getArticleId(article);

                      final likeCount = _likeCounts[articleId] ?? 0;
                      final dislikeCount = _dislikeCounts[articleId] ?? 0;
                      final isLiked = _likedArticles[articleId] ?? false;
                      final isDisliked = _dislikedArticles[articleId] ?? false;
                      final isSaved = _savedArticles.contains(articleId);

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image with timestamp overlay
                              Stack(
                                children: [
                                  imageUrl.isNotEmpty
                                      ? SizedBox(
                                          width: MediaQuery.of(context).size.width,
                                          height:
                                              MediaQuery.of(context).size.height /
                                                  3,
                                          child: Image.network(
                                            imageUrl,
                                            fit: BoxFit.cover,
                                            loadingBuilder:
                                                (context, child, loadingProgress) {
                                              if (loadingProgress == null) {
                                                return child;
                                              }
                                              return Center(
                                                child: CircularProgressIndicator(
                                                  value: loadingProgress
                                                              .expectedTotalBytes !=
                                                          null
                                                      ? loadingProgress
                                                              .cumulativeBytesLoaded /
                                                          (loadingProgress
                                                                  .expectedTotalBytes ??
                                                              1)
                                                      : null,
                                                ),
                                              );
                                            },
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return Container(
                                                color: Colors.grey,
                                                height: MediaQuery.of(context)
                                                        .size
                                                        .height /
                                                    3,
                                              );
                                            },
                                          ),
                                        )
                                      : Container(
                                          width: MediaQuery.of(context).size.width,
                                          height:
                                              MediaQuery.of(context).size.height /
                                                  3,
                                          color: Colors.grey,
                                        ),
                                  
                                  // Timestamp badge
                                  if (createdDate.isNotEmpty)
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.7),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: Colors.red.withOpacity(0.5),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.access_time,
                                              color: Colors.white70,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              createdDate,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  description,
                                  style: const TextStyle(
                                      fontSize: 15, color: Colors.white70),
                                ),
                              ),
                              const SizedBox(height: 15),

                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: ReporterInfo(
                                  likeCount: likeCount,
                                  dislikeCount: dislikeCount,
                                  isLiked: isLiked,
                                  isDisliked: isDisliked,
                                  isSaved: isSaved,
                                  onLike: () => _handleLike(article),
                                  onDislike: () => _handleDislike(article),
                                  onSave: () => _handleSave(article),
                                  onShare: () => _handleShare(article),
                                ),
                              ),

                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}