import 'package:flutter/material.dart';

class ReporterInfo extends StatelessWidget {
  final String reporterName;
  final String imgPath;
  final int likeCount;
  final int dislikeCount;
  final bool isLiked;
  final bool isDisliked;
  final bool isSaved;
  final VoidCallback onLike;
  final VoidCallback onDislike;
  final VoidCallback onSave;
  final VoidCallback onShare;

  const ReporterInfo({
    super.key,
    this.reporterName = "Venkat",
    this.imgPath = "assets/dummy_reporter.png",
    this.likeCount = 0,
    this.dislikeCount = 0,
    this.isLiked = false,
    this.isDisliked = false,
    this.isSaved = false,
    required this.onLike,
    required this.onDislike,
    required this.onSave,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage(imgPath),
              onBackgroundImageError: (exception, stackTrace) {
                // Handle image load error
              },
              child: imgPath.isEmpty
                  ? const Icon(Icons.person, size: 16)
                  : null,
            ),
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Text(
          reporterName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const Spacer(),
        
        // Like button with count
        GestureDetector(
          onTap: onLike,
          child: Column(
            children: [
              Icon(
                Icons.thumb_up_alt_outlined,
                color: isLiked ? Colors.red : Colors.white,
                size: 28,
              ),
              const SizedBox(height: 2),
              Text(
                likeCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        
        // Dislike button with count
        GestureDetector(
          onTap: onDislike,
          child: Column(
            children: [
              Icon(
                Icons.thumb_down_alt_outlined,
                color: isDisliked ? Colors.red : Colors.white,
                size: 28,
              ),
              const SizedBox(height: 2),
              Text(
                dislikeCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        
        // Share button (WhatsApp or generic share)
        GestureDetector(
          onTap: onShare,
          child: const Icon(
            Icons.share,
            color: Colors.white,
            size: 28,
          ),
        ),
      ],
    );
  }
}