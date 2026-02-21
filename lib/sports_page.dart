import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:popbites/reporter_info.dart';

class SportsPage extends StatefulWidget {
  final Function(List<Map<String, dynamic>>)? onSaveArticle;
  final String userId;

  const SportsPage({super.key, this.onSaveArticle, required this.userId});

  @override
  SportsPageState createState() => SportsPageState();
}

class SportsPageState extends State<SportsPage> {
  List<dynamic> _newsArticles = [];
  bool _isLoading = true;
  Map<String, int> _likeCounts = {};
  Map<String, int> _dislikeCounts = {};
  Map<String, bool> _likedArticles = {};
  Map<String, bool> _dislikedArticles = {};

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _fetchSportsNews();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final likeCountsJson = prefs.getString('like_counts') ?? '{}';
    _likeCounts = Map<String, int>.from(json.decode(likeCountsJson));

    final dislikeCountsJson = prefs.getString('dislike_counts') ?? '{}';
    _dislikeCounts = Map<String, int>.from(json.decode(dislikeCountsJson));

    final likedJson = prefs.getString('liked_articles') ?? '{}';
    _likedArticles = Map<String, bool>.from(json.decode(likedJson));

    final dislikedJson = prefs.getString('disliked_articles') ?? '{}';
    _dislikedArticles = Map<String, bool>.from(json.decode(dislikedJson));

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('like_counts', json.encode(_likeCounts));
    await prefs.setString('dislike_counts', json.encode(_dislikeCounts));
    await prefs.setString('liked_articles', json.encode(_likedArticles));
    await prefs.setString('disliked_articles', json.encode(_dislikedArticles));
  }

  String _getArticleId(Map<String, dynamic> article) {
    return article['id']?.toString() ?? article['title'] ?? '';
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

  void _handleShare(Map<String, dynamic> article) {
    final title = article['title'] ?? 'Check out this article';
    final description = article['description'] ?? '';
    final imageUrl = article['image_url'] ?? '';

    final shareText = '$title\n\n$description\n\n$imageUrl';

    Share.share(shareText, subject: title);
  }

  Future<void> _fetchSportsNews() async {
    final url = 'https://popbites.in/api/cat_api.php?cid=4';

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
      debugPrint('Error fetching sports news: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Sports News'),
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
                                          MediaQuery.of(context).size.height / 3,
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) {
                                            return child;
                                          }
                                          return Center(
                                            child: CircularProgressIndicator(
                                              value:
                                                  loadingProgress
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
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey,
                                            height:
                                                MediaQuery.of(context).size.height /
                                                3,
                                            child: const Center(
                                              child: Icon(
                                                Icons.broken_image,
                                                color: Colors.white,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  : Container(
                                      width: MediaQuery.of(context).size.width,
                                      height:
                                          MediaQuery.of(context).size.height / 3,
                                      color: Colors.grey,
                                      child: const Center(
                                        child: Icon(
                                          Icons.image_not_supported,
                                          color: Colors.white,
                                        ),
                                      ),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
                            child: Text(
                              description,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),

                          // Reporter Info (without save)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: ReporterInfo(
                              likeCount: likeCount,
                              dislikeCount: dislikeCount,
                              isLiked: isLiked,
                              isDisliked: isDisliked,
                              isSaved: false, // Always false since save is removed
                              onLike: () => _handleLike(article),
                              onDislike: () => _handleDislike(article),
                              onSave: () {}, // Empty callback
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