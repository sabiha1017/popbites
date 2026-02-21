import 'package:flutter/material.dart';

class VideosPage extends StatelessWidget {
  const VideosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Videos', // Title for the page
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black, // AppBar background color to match the theme
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0), // Padding around the content
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Align text to the left
          children: [
            // Title for the videos section
            const Text(
              'Videos',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10), // Space between title and video list

            // List of videos (you can replace this with real video data)
            Expanded(
              child: ListView.builder(
                itemCount: 10, // Placeholder for 10 video items
                itemBuilder: (context, index) {
                  return Card(
                    color: Colors.black54, // Dark background for each video card
                    margin: EdgeInsets.symmetric(vertical: 8.0), // Space between cards
                    child: ListTile(
                      leading: Icon(Icons.play_circle_outline, color: Colors.red, size: 40), // Play icon for video
                      title: Text('Video Title $index', style: TextStyle(color: Colors.white)), // Placeholder text for video title
                      subtitle: Text('Video description or details', style: TextStyle(color: Colors.white70)), // Placeholder for video description
                      onTap: () {
                        // Implement navigation to the video or video player page
                        // Navigator.push(...)
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
