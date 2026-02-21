import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ProfilePage extends StatefulWidget {
  final String email;
  final String userId;
  final List<Map<String, dynamic>> savedNews;

  const ProfilePage({
    super.key,
    required this.email,
    required this.userId,
    required this.savedNews,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Like, Dislike counts and states
  List<int> likeCounts = [];
  List<int> dislikeCounts = [];
  List<bool> likedNews = [];
  List<bool> dislikedNews = [];
  List<Map<String, dynamic>> displayedNews = [];

  @override
  void initState() {
    super.initState();
    _loadSavedNews();
  }

  // Load saved news from SharedPreferences
  Future<void> _loadSavedNews() async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'saved_news_${widget.userId}';
    final String? savedNewsJson = prefs.getString(key);

    if (savedNewsJson != null && savedNewsJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = json.decode(savedNewsJson);
        setState(() {
          displayedNews = decoded
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        });
      } catch (e) {
        // ignore: avoid_print
        print('Error loading saved news: $e');
        setState(() {
          displayedNews = List.from(widget.savedNews);
        });
      }
    } else {
      setState(() {
        displayedNews = List.from(widget.savedNews);
      });
    }

    _initializeStates();
  }

  void _initializeStates() {
    likeCounts = List.filled(displayedNews.length, 0);
    dislikeCounts = List.filled(displayedNews.length, 0);
    likedNews = List.filled(displayedNews.length, false);
    dislikedNews = List.filled(displayedNews.length, false);
    _loadUserPreferences();
  }

  Future<void> _loadUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      for (int i = 0; i < displayedNews.length; i++) {
        final articleId = displayedNews[i]['id']?.toString() ?? i.toString();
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
    if (index >= likedNews.length || index >= likeCounts.length) return;

    final articleId =
        displayedNews[index]['id']?.toString() ?? index.toString();

    setState(() {
      if (likedNews[index]) {
        likedNews[index] = false;
        likeCounts[index]--;
      } else {
        likedNews[index] = true;
        likeCounts[index]++;

        if (index < dislikedNews.length && dislikedNews[index]) {
          dislikedNews[index] = false;
          if (index < dislikeCounts.length) {
            dislikeCounts[index]--;
          }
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
    if (index >= dislikedNews.length || index >= dislikeCounts.length) return;

    final articleId =
        displayedNews[index]['id']?.toString() ?? index.toString();

    setState(() {
      if (dislikedNews[index]) {
        dislikedNews[index] = false;
        dislikeCounts[index]--;
      } else {
        dislikedNews[index] = true;
        dislikeCounts[index]++;

        if (index < likedNews.length && likedNews[index]) {
          likedNews[index] = false;
          if (index < likeCounts.length) {
            likeCounts[index]--;
          }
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
    final article = displayedNews[index];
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
      body: Column(
        children: [
          // PopBites Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'PopBites',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),

          // Rest of the content
          Expanded(
            child: displayedNews.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.bookmark_border,
                          size: 80,
                          color: Colors.white38,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'No Saved News',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Bookmark news to see them here',
                          style: TextStyle(color: Colors.white38, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : PageView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: displayedNews.length,
                    itemBuilder: (ctx, index) {
                      final article = displayedNews[index];
                      final title = article['title'] ?? 'No Title';
                      final description =
                          article['description'] ?? 'No Description';
                      final imageUrl = article['image_url'] ?? '';

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            // Scrollable content area
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Image
                                    imageUrl.isNotEmpty
                                        ? SizedBox(
                                            width: MediaQuery.of(
                                              context,
                                            ).size.width,
                                            height:
                                                MediaQuery.of(
                                                  context,
                                                ).size.height /
                                                3,
                                            child: ClipRRect(
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                    top: Radius.circular(10),
                                                  ),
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
                                                      color: Colors.red,
                                                    ),
                                                  );
                                                },
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      return Container(
                                                        color: Colors.grey[800],
                                                        child: const Icon(
                                                          Icons
                                                              .image_not_supported,
                                                          color: Colors.white54,
                                                          size: 50,
                                                        ),
                                                      );
                                                    },
                                              ),
                                            ),
                                          )
                                        : Container(
                                            width: MediaQuery.of(
                                              context,
                                            ).size.width,
                                            height:
                                                MediaQuery.of(
                                                  context,
                                                ).size.height /
                                                3,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[800],
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                    top: Radius.circular(10),
                                                  ),
                                            ),
                                            child: const Icon(
                                              Icons.image_not_supported,
                                              color: Colors.white54,
                                              size: 50,
                                            ),
                                          ),

                                    // Title
                                    Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    // Description
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0,
                                      ),
                                      child: Text(
                                        description,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Share icons row (WhatsApp + Share) - First line
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0,
                                      ),
                                      child: Row(
                                        children: [
                                          // WhatsApp Share
                                          InkWell(
                                            onTap: () => _handleShare(index),
                                            child: Container(
                                              padding: const EdgeInsets.all(
                                                10.0,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF25D366),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: const [
                                                  Icon(
                                                    Icons.chat,
                                                    color: Colors.white,
                                                    size: 20,
                                                  ),
                                                  SizedBox(width: 6),
                                                  Text(
                                                    'WhatsApp',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),

                                          // Share Button
                                          InkWell(
                                            onTap: () => _handleShare(index),
                                            child: Container(
                                              padding: const EdgeInsets.all(
                                                10.0,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.red,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: const [
                                                  Icon(
                                                    Icons.share,
                                                    color: Colors.white,
                                                    size: 20,
                                                  ),
                                                  SizedBox(width: 6),
                                                  Text(
                                                    'Share',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Like, Dislike, Saved buttons row - Second line
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          // Like Button with Count
                                          InkWell(
                                            onTap: () => _handleLike(index),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.grey[800],
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    index < likedNews.length &&
                                                            likedNews[index]
                                                        ? Icons.thumb_up
                                                        : Icons
                                                              .thumb_up_outlined,
                                                    color:
                                                        index <
                                                                likedNews
                                                                    .length &&
                                                            likedNews[index]
                                                        ? Colors.blue
                                                        : Colors.red,
                                                    size: 22,
                                                  ),
                                                  if (index <
                                                      likeCounts.length) ...[
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      '${likeCounts[index]}',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),

                                          // Dislike Button with Count
                                          InkWell(
                                            onTap: () => _handleDislike(index),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.grey[800],
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    index <
                                                                dislikedNews
                                                                    .length &&
                                                            dislikedNews[index]
                                                        ? Icons.thumb_down
                                                        : Icons
                                                              .thumb_down_outlined,
                                                    color: Colors.red,
                                                    size: 22,
                                                  ),
                                                  if (index <
                                                      dislikeCounts.length) ...[
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      '${dislikeCounts[index]}',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),

                                          // Saved indicator
                                          Container(
                                            padding: const EdgeInsets.all(8.0),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[800],
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.bookmark,
                                              color: Colors.yellow,
                                              size: 22,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 15),

                                    // Reporter Info
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0,
                                      ),
                                      child: Row(
                                        children: const [
                                          CircleAvatar(
                                            radius: 18,
                                            backgroundColor: Colors.red,
                                            child: Icon(
                                              Icons.person,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Venkat',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
