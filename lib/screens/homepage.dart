import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We use MediaQuery to get the screen width for responsiveness
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF313338),
      appBar: AppBar(
        title: const Text(
          "Reddog",
          style: TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 1.2, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E1F22),
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          // Changed from 67.0 to a responsive 5% of screen width
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              const SizedBox(height: 20),

              const VideoPostCard(
                userName: "Steve from Minecraft",
                userTag: "#CLIP",
                videoUrl: 'https://cdn.pixabay.com/video/2020/07/22/45302-442657799_large.mp4',
                caption: "Check out this crazy movement!",
              ),

              const VideoPostCard(
                userName: "Ninja",
                userTag: "#CLIP",
                videoUrl: 'https://cdn.pixabay.com/video/2020/04/29/37585-414024825_large.mp4',
                caption: "Look what I did xd",
              ),

              const VideoPostCard(
                userName: "67Guy",
                userTag: "#CLIP",
                videoUrl: 'https://media.istockphoto.com/id/1340628347/video/man-holding-number-67-sign-cheerful-white-bearded-good-looking-man-in-yellow-sweater-shows.mp4?s=mp4-640x640-is&k=20&c=JsN_bhoKae1TJxFkzMsx3eB4fKfcBjD6s69J-ti6jCI=',
                caption: "67 67 67 67",
              ),

              postCard(
                userName: "JeremyNig",
                userTag: "#RPG",
                caption: "Bro, this is the hardest boss ever",
                imageUrl: "https://static1.srcdn.com/wordpress/wp-content/uploads/2022/03/Malenia-Boss-Battle-In-Elden-Ring.jpg",
              ),

              postCard(
                userName: "xQc",
                userTag: "#RPG",
                caption: "This game's graphics are actually insane.",
                imageUrl: "https://cdn.mos.cms.futurecdn.net/naCe5LcSfwSenkNupkeJa5.jpg",
              ),

              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget postCard({required String imageUrl, required String userName, required String userTag, required String caption}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2D31),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(backgroundColor: Colors.indigoAccent, child: Text(userName[0])),
            title: Row(
              children: [
                Text(userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Text(userTag, style: const TextStyle(color: Colors.indigoAccent, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(caption, style: const TextStyle(color: Colors.white, fontSize: 14)),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(imageUrl, fit: BoxFit.cover, width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}

class VideoPostCard extends StatefulWidget {
  final String videoUrl;
  final String userName;
  final String userTag;
  final String caption;

  const VideoPostCard({super.key, required this.videoUrl, required this.userName, required this.userTag, required this.caption});

  @override
  State<VideoPostCard> createState() => _VideoPostCardState();
}

class _VideoPostCardState extends State<VideoPostCard> {
  late VideoPlayerController _controller;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _initializeVideo() {
    _isError = false;
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _controller.setLooping(true);
          _controller.setVolume(0.0);
          _controller.play();
        }
      }).catchError((error) {
        if (mounted) {
          setState(() {
            _isError = true;
          });
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2D31),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.indigoAccent,
              child: Text(widget.userName[0], style: const TextStyle(color: Colors.white)),
            ),
            title: Text(widget.userName,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(widget.caption, style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 10),

          GestureDetector(
            onTap: () {
              if (_controller.value.isInitialized) {
                setState(() {
                  _controller.value.isPlaying ? _controller.pause() : _controller.play();
                });
              } else if (_isError) {
                _initializeVideo();
              }
            },
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(color: Colors.black),

                    if (_controller.value.isInitialized)
                      VideoPlayer(_controller)
                    else if (_isError)
                      const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, color: Colors.red, size: 40),
                          Text("Failed to load video", style: TextStyle(color: Colors.white)),
                        ],
                      )
                    else
                      const CircularProgressIndicator(color: Colors.indigoAccent),

                    if (_controller.value.isInitialized && !_controller.value.isPlaying)
                      const Icon(Icons.play_arrow, color: Colors.white, size: 60),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}