import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'reporter_info.dart';

class NriNewsPage extends StatefulWidget {
  const NriNewsPage({super.key});

  @override
  NriNewsPageState createState() => NriNewsPageState();
}

class NriNewsPageState extends State<NriNewsPage> {
  List<dynamic> _newsArticles = [];
  bool _isLoading = true;

  List<bool> likedNews = [];
  List<bool> dislikedNews = [];
  List<bool> savedNews = [];
  List<int> likeCounts = [];
  List<int> dislikeCounts = [];

  Future<void> _fetchNriNews() async {
    const url = 'https://popbites.in/api/cat_api.php?cid=6';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['data'] != null) {
          setState(() {
            _newsArticles = data['data'];
            _isLoading = false;
            likedNews = List.filled(_newsArticles.length, false);
            dislikedNews = List.filled(_newsArticles.length, false);
            savedNews = List.filled(_newsArticles.length, false);
            likeCounts = List.filled(_newsArticles.length, 0);
            dislikeCounts = List.filled(_newsArticles.length, 0);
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

  void _handleLike(int index) {
    setState(() {
      if (likedNews[index]) {
        likedNews[index] = false;
        likeCounts[index]--;
      } else {
        likedNews[index] = true;
        likeCounts[index]++;
        if (dislikedNews[index]) {
          dislikedNews[index] = false;
          dislikeCounts[index]--;
        }
      }
    });
  }

  void _handleDislike(int index) {
    setState(() {
      if (dislikedNews[index]) {
        dislikedNews[index] = false;
        dislikeCounts[index]--;
      } else {
        dislikedNews[index] = true;
        dislikeCounts[index]++;
        if (likedNews[index]) {
          likedNews[index] = false;
          likeCounts[index]--;
        }
      }
    });
  }

  void _handleSave(int index) {
    setState(() {
      savedNews[index] = !savedNews[index];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          savedNews[index] ? 'Article saved!' : 'Article unsaved',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _handleShare(int index) {
    final article = _newsArticles[index];
    final title = article['title'] ?? 'No title';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing: $title'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchNriNews();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
         automaticallyImplyLeading: false,
        title: const Text('NRI News'),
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
                                    fontSize: 15,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 15),

                              // ReporterInfo widget with required callbacks
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: ReporterInfo(
                                  likeCount: likeCounts[index],
                                  dislikeCount: dislikeCounts[index],
                                  isLiked: likedNews[index],
                                  isDisliked: dislikedNews[index],
                                  isSaved: savedNews[index],
                                  onLike: () => _handleLike(index),
                                  onDislike: () => _handleDislike(index),
                                  onSave: () => _handleSave(index),
                                  onShare: () => _handleShare(index),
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