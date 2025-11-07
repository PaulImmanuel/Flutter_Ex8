import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: "Video Search using Firestore",
    home: VideoSearchScreen(),
  ));
}

class VideoSearchScreen extends StatefulWidget {
  const VideoSearchScreen({super.key});
  @override
  State<VideoSearchScreen> createState() => _VideoSearchScreenState();
}

class _VideoSearchScreenState extends State<VideoSearchScreen> {
  final TextEditingController _titleController = TextEditingController();
  String _statusMessage = "";
  Map<String, dynamic>? _videoData;

  // This function searches Firestore
  Future<void> _searchVideo() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() {
        _statusMessage = "Please enter a video title.";
        _videoData = null;
      });
      return;
    }

    // Query the 'videos' collection
    final querySnapshot = await FirebaseFirestore.instance
        .collection('videos')
        .where('title', isEqualTo: title) // Search by the 'title' field
        .get();

    if (querySnapshot.docs.isEmpty) {
      // No document was found with that title
      setState(() {
        _statusMessage = "Video not found";
        _videoData = null;
      });
    } else {
      // A video was found! Get its data
      final video = querySnapshot.docs.first.data();
      setState(() {
        _statusMessage = "";
        _videoData = video;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Video Search using Firestore"),
        backgroundColor: Colors.blue, // Changed to our app's theme
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Enter video title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _searchVideo,
              child: const Text("Search"),
            ),
            const SizedBox(height: 20),

            // --- This section displays the results ---

            // Display a status message if one exists (like "Video not found")
            if (_statusMessage.isNotEmpty)
              Text(
                _statusMessage,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),

            // If we found data (_videoData is not null), show the Card
            if (_videoData != null) ...[
              SizedBox(
                width: double.infinity,
                child: Card(
                  margin: const EdgeInsets.only(top: 20),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Display the fields from our 'videos' collection
                        Text("Title: ${_videoData!['title']}",
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        
                        Text("Subject: ${_videoData!['subject']}"),
                        
                        Text("URL: ${_videoData!['url']}",
                            overflow: TextOverflow.ellipsis),
                        
                        // --- This is our "Warning" condition ---
                        // It replaces the "Low Stock!" logic
                        if ((_videoData!['subject'] ?? '')
                                .toString()
                                .toLowerCase() ==
                            'games')
                          const Padding(
                            padding: EdgeInsets.only(top: 8.0),
                            child: Text(
                              "Warning: Non-Educational Subject",
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ],
        ),
      ),
    );
  }
}