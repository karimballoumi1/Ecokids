import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoBackground extends StatefulWidget {
  const VideoBackground({Key? key}) : super(key: key);

  @override
  State<VideoBackground> createState() => _VideoBackgroundState();
}

class _VideoBackgroundState extends State<VideoBackground> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.asset('lib/assets/video/back.mp4');
      await _controller.initialize();
      
      setState(() {
        _isInitialized = true;
      });
      
      _controller.setLooping(true);
      _controller.setVolume(0.0); // Mute the video
      _controller.play();
      
      print('Flappy Bird: Video background loaded and playing');
    } catch (e) {
      print('Flappy Bird: Error loading video: $e');
      setState(() {
        _isInitialized = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      // Fallback gradient while video loads or if it fails
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4A90E2),
              Color(0xFF87CEEB),
              Color(0xFFB0E0E6),
            ],
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Video layer
        SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller.value.size.width,
              height: _controller.value.size.height,
              child: VideoPlayer(_controller),
            ),
          ),
        ),
        
        // Semi-transparent overlay to reduce video opacity
        Container(
          color: Colors.black.withOpacity(0.5), // 50% opacity - adjust this value
        ),
      ],
    );
  }
}
