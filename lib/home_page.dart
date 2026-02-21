// ignore_for_file: deprecated_member_use, duplicate_ignore, unused_field, curly_braces_in_flow_control_structures

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

class HomePage extends StatefulWidget {
  final Function(List<Map<String, dynamic>>) onSaveArticle;
  final String userId;
  final void Function(int index) onOpenSavedNews;
  final Function(bool)? onBottomBarVisibilityChange;

  const HomePage({
    super.key,
    required this.onSaveArticle,
    required this.userId,
    required this.onOpenSavedNews,
    this.onBottomBarVisibilityChange,
  });

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  List<dynamic> _newsArticles = [];
  bool _isLoading = true;
  String _errorMessage = '';

  // Like, Dislike counts and states
  List<int> likeCounts = [];
  List<int> dislikeCounts = [];
  List<bool> likedNews = [];
  List<bool> dislikedNews = [];

  // ✅ Track which articles are expanded
  List<bool> isExpanded = [];

  // Bottom bar visibility controls (only for main navigation, not like/dislike bar)
  // ignore: prefer_final_fields
  bool _showBottomBar = true;
  Timer? _hideTimer;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _fetchHomeNews();

    // No animation needed - like/dislike bar stays visible
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _animationController.forward(); // Keep it visible
    _startHideTimer();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 2), () {
      // ✅ 2 seconds instead of 3
      if (mounted) {
        // Only notify parent to hide main bottom nav
        widget.onBottomBarVisibilityChange?.call(false);
      }
    });
  }

  void _onUserInteraction() {
    // Show main bottom nav when user interacts
    widget.onBottomBarVisibilityChange?.call(true);
    _startHideTimer();
  }

  Future<void> _fetchHomeNews() async {
    final url = 'https://popbites.in/api/latestnews_api.php';

    try {
      debugPrint('Fetching news from: $url');
      final response = await http.get(Uri.parse(url));

      debugPrint('Response status code: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        debugPrint('Decoded data: $data');
        debugPrint('Data type: ${data.runtimeType}');

        List<dynamic>? articles;

        if (data is Map) {
          if (data['data'] != null) {
            articles = data['data'] as List<dynamic>?;
          } else if (data['articles'] != null) {
            articles = data['articles'] as List<dynamic>?;
          } else if (data['news'] != null) {
            articles = data['news'] as List<dynamic>?;
          } else if (data['results'] != null) {
            articles = data['results'] as List<dynamic>?;
          }

          debugPrint('Found articles: ${articles?.length ?? 0}');
        } else if (data is List) {
          articles = data;
          debugPrint(
            'Response is directly a list with ${articles.length} items',
          );
        }

        if (articles != null && articles.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _newsArticles = articles!;
            _isLoading = false;
            _errorMessage = '';

            likeCounts = List.filled(_newsArticles.length, 0);
            dislikeCounts = List.filled(_newsArticles.length, 0);
            likedNews = List.filled(_newsArticles.length, false);
            dislikedNews = List.filled(_newsArticles.length, false);
            isExpanded = List.filled(
              _newsArticles.length,
              false,
            ); // ✅ Initialize expansion state
          });

          await _loadUserPreferences();
        } else {
          throw Exception(
            'No articles found in response. Keys available: ${data is Map ? data.keys.join(", ") : "Response is not a Map"}',
          );
        }
      } else {
        throw Exception(
          'Server returned ${response.statusCode}: ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error fetching news: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading news: $e';
      });
    }
  }

  Future<void> _loadUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      for (int i = 0; i < _newsArticles.length; i++) {
        final articleId = _newsArticles[i]['id']?.toString() ?? i.toString();
        likedNews[i] =
            prefs.getBool('${widget.userId}_liked_$articleId') ?? false;
        dislikedNews[i] =
            prefs.getBool('${widget.userId}_disliked_$articleId') ?? false;

        likeCounts[i] = prefs.getInt('count_liked_$articleId') ?? 0;
        dislikeCounts[i] = prefs.getInt('count_disliked_$articleId') ?? 0;
      }
    });
  }

  Future<void> _saveUserPreference(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is int) {
      await prefs.setInt(key, value);
    }
  }

  void _handleLike(int index) {
    _onUserInteraction();
    if (index < 0 || index >= _newsArticles.length) return;

    final articleId =
        _newsArticles[index]['id']?.toString() ?? index.toString();

    setState(() {
      if (likedNews[index]) {
        likedNews[index] = false;
        likeCounts[index] = (likeCounts[index] > 0) ? likeCounts[index] - 1 : 0;
      } else {
        likedNews[index] = true;
        likeCounts[index]++;

        if (dislikedNews[index]) {
          dislikedNews[index] = false;
          dislikeCounts[index] = (dislikeCounts[index] > 0)
              ? dislikeCounts[index] - 1
              : 0;
          _saveUserPreference('${widget.userId}_disliked_$articleId', false);
          _saveUserPreference(
            'count_disliked_$articleId',
            dislikeCounts[index],
          );
        }
      }
    });

    _saveUserPreference('${widget.userId}_liked_$articleId', likedNews[index]);
    _saveUserPreference('count_liked_$articleId', likeCounts[index]);
  }

  void _handleDislike(int index) {
    _onUserInteraction();
    if (index < 0 || index >= _newsArticles.length) return;

    final articleId =
        _newsArticles[index]['id']?.toString() ?? index.toString();

    setState(() {
      if (dislikedNews[index]) {
        dislikedNews[index] = false;
        dislikeCounts[index] = (dislikeCounts[index] > 0)
            ? dislikeCounts[index] - 1
            : 0;
      } else {
        dislikedNews[index] = true;
        dislikeCounts[index]++;

        if (likedNews[index]) {
          likedNews[index] = false;
          likeCounts[index] = (likeCounts[index] > 0)
              ? likeCounts[index] - 1
              : 0;
          _saveUserPreference('${widget.userId}_liked_$articleId', false);
          _saveUserPreference('count_liked_$articleId', likeCounts[index]);
        }
      }
    });

    _saveUserPreference(
      '${widget.userId}_disliked_$articleId',
      dislikedNews[index],
    );
    _saveUserPreference('count_disliked_$articleId', dislikeCounts[index]);
  }

  void _handleShare(int index) {
    _onUserInteraction();
    if (index < 0 || index >= _newsArticles.length) return;

    final article = _newsArticles[index];
    final title = article['title'] ?? 'No Title';
    final description = article['description'] ?? 'No Description';
    final imageUrl = article['image_url'] ?? '';

    final shareText =
        '''*$title*

$description

🔗 Read more on PopBites${imageUrl.isNotEmpty ? '\n📷 $imageUrl' : ''}''';

    Share.share(shareText, subject: title);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _onUserInteraction,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.red))
            : _errorMessage.isNotEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _errorMessage = '';
                        });
                        _fetchHomeNews();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : _newsArticles.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.article_outlined,
                      color: Colors.white54,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No articles available',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _isLoading = true);
                        _fetchHomeNews();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('Refresh'),
                    ),
                  ],
                ),
              )
            : PageView.builder(
                onPageChanged: (index) => _onUserInteraction(),
                itemCount: _newsArticles.length,
                itemBuilder: (ctx, index) {
                  final article = _newsArticles[index];
                  final title = article['title'] ?? 'No Title';
                  final description =
                      article['description'] ?? 'No Description';
                  final imageUrl = article['image_url'] ?? '';
                  final createdDate = article['created_date'] ?? '';

                  return Stack(
                    children: [
                      // Main content
                      Container(
                        margin: EdgeInsets.zero,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.zero,
                        ),
                        child: Column(
                          children: [
                            // Image section
                            Stack(
                              children: [
                            imageUrl.isNotEmpty
                                ? SizedBox(
                                    width: MediaQuery.of(context).size.width,
                                    height:
                                        MediaQuery.of(context).size.height *
                                        0.35,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.zero,
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null)
                                            return child;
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
                                              color: Colors.red,
                                            ),
                                          );
                                        },
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return Container(
                                                color: Colors.grey[800],
                                                child: const Icon(
                                                  Icons.image_not_supported,
                                                  color: Colors.white54,
                                                  size: 50,
                                                ),
                                              );
                                            },
                                      ),
                                    ),
                                  )
                                : Container(
                                    width: MediaQuery.of(context).size.width,
                                    height:
                                        MediaQuery.of(context).size.height *
                                        0.35,
                                    color: Colors.grey[800],
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.white54,
                                      size: 50,
                                    ),
                                  ),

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

                        // Content section
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),

                                // ✅ FULL TEXT - Only show "more" if description > 5000 chars
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          description,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                          maxLines: isExpanded[index]
                                              ? null
                                              : (description.length > 5000 ? 4 : null), // ✅ Show full text unless > 5000 chars
                                          overflow: isExpanded[index]
                                              ? TextOverflow.visible
                                              : (description.length > 5000 ? TextOverflow.ellipsis : TextOverflow.visible),
                                        ),

                                        // Show "more" or "less" button ONLY if text is > 5000 characters
                                        if (description.length > 5000)
                                          GestureDetector(
                                            onTap: () {
                                              _onUserInteraction();
                                              setState(() {
                                                isExpanded[index] =
                                                    !isExpanded[index]; // ✅ Toggle expand/collapse
                                              });
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                top: 4,
                                              ),
                                              child: Text(
                                                isExpanded[index]
                                                    ? 'show less'
                                                    : '...more',
                                                style: const TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(height: 60), // ✅ Space for bottom bar
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // ✅ Bottom bar positioned at the bottom
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.zero,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 16.0,
                      ),
                          child: Row(
                            children: [
                              // ✅ Small "Venkat" text (no profile icon)
                              const Text(
                                'Venkat',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              
                              const Spacer(),

                              // ✅ Like button
                              InkWell(
                                onTap: () => _handleLike(index),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        likedNews[index]
                                            ? Icons.thumb_up
                                            : Icons.thumb_up_outlined,
                                        color: likedNews[index]
                                            ? Colors.blue
                                            : Colors.red,
                                        size: 24,
                                      ),
                                      Text(
                                        '${likeCounts[index]}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ✅ Dislike button
                              InkWell(
                                onTap: () => _handleDislike(index),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        dislikedNews[index]
                                            ? Icons.thumb_down
                                            : Icons.thumb_down_outlined,
                                        color: Colors.red,
                                        size: 24,
                                      ),
                                      Text(
                                        '${dislikeCounts[index]}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ✅ Share button
                              InkWell(
                                onTap: () => _handleShare(index),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  child: const Icon(
                                    Icons.share,
                                    color: Colors.red,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}