import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:popbites/reporter_info.dart';

class AndhraPage extends StatefulWidget {
  final Function(List<Map<String, dynamic>>)? onSaveArticle;
  final String userId;

  const AndhraPage({
    super.key,
    this.onSaveArticle,
    required this.userId,
  });

  @override
  AndhraPageState createState() => AndhraPageState();
}

class AndhraPageState extends State<AndhraPage> {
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
    _fetchAndhraNews();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    
    final likeCountsJson = prefs.getString('andhra_like_counts') ?? '{}';
    _likeCounts = Map<String, int>.from(json.decode(likeCountsJson));
    
    final dislikeCountsJson = prefs.getString('andhra_dislike_counts') ?? '{}';
    _dislikeCounts = Map<String, int>.from(json.decode(dislikeCountsJson));
    
    final likedJson = prefs.getString('andhra_liked_articles') ?? '{}';
    _likedArticles = Map<String, bool>.from(json.decode(likedJson));
    
    final dislikedJson = prefs.getString('andhra_disliked_articles') ?? '{}';
    _dislikedArticles = Map<String, bool>.from(json.decode(dislikedJson));
    
    final savedList = prefs.getStringList('andhra_saved_articles') ?? [];
    _savedArticles = Set<String>.from(savedList);
    
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString('andhra_like_counts', json.encode(_likeCounts));
    await prefs.setString('andhra_dislike_counts', json.encode(_dislikeCounts));
    await prefs.setString('andhra_liked_articles', json.encode(_likedArticles));
    await prefs.setString('andhra_disliked_articles', json.encode(_dislikedArticles));
    await prefs.setStringList('andhra_saved_articles', _savedArticles.toList());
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

  void _handleSave(Map<String, dynamic> article) async {
    final articleId = _getArticleId(article);
    
    setState(() {
      if (_savedArticles.contains(articleId)) {
        _savedArticles.remove(articleId);
      } else {
        _savedArticles.add(articleId);
      }
    });
    
    await _savePreferences();
    
    final prefs = await SharedPreferences.getInstance();
    final savedArticlesList = prefs.getStringList('andhra_saved_articles_data') ?? [];
    
    if (_savedArticles.contains(articleId)) {
      final articleData = Map<String, dynamic>.from(article);
      savedArticlesList.add(json.encode(articleData));
      await prefs.setStringList('andhra_saved_articles_data', savedArticlesList);
      
      if (widget.onSaveArticle != null) {
        final allSavedArticles = savedArticlesList
            .map((e) => Map<String, dynamic>.from(json.decode(e)))
            .toList();
        widget.onSaveArticle!(allSavedArticles);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Article saved'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } else {
      savedArticlesList.removeWhere((item) {
        final decoded = json.decode(item);
        return _getArticleId(decoded) == articleId;
      });
      await prefs.setStringList('andhra_saved_articles_data', savedArticlesList);
      
      if (widget.onSaveArticle != null) {
        final allSavedArticles = savedArticlesList
            .map((e) => Map<String, dynamic>.from(json.decode(e)))
            .toList();
        widget.onSaveArticle!(allSavedArticles);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Article removed from saved'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _handleShare(Map<String, dynamic> article) {
    final title = article['title'] ?? 'Check out this article';
    final description = article['description'] ?? '';
    final imageUrl = article['image_url'] ?? '';
    
    final shareText = '$title\n\n$description\n\n$imageUrl';
    
    Share.share(shareText, subject: title);
  }

  Future<void> _fetchAndhraNews() async {
    final url = 'https://popbites.in/api/cat_api.php?cid=2';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
         automaticallyImplyLeading: false,
        title: const Text('Andhra News'),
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
                                  // Timestamp badge overlay
                                  if (createdDate.isNotEmpty)
                                    Positioned(
                                      top: 16,
                                      right: 16,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.7),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.access_time,
                                              color: Colors.white,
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

                              // Reporter Info with counts
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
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