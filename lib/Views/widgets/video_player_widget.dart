import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../../JsonModels/video_model.dart';
import 'package:screen_brightness/screen_brightness.dart';

class VideoPlayerWidget extends StatefulWidget {
  final VideoModel video;

  const VideoPlayerWidget({super.key, required this.video});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _showControls = true;
  double _volume = 1.0;
  double _brightness = 0.5;
  bool _isFullScreen = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _controller = VideoPlayerController.asset(widget.video.path);
    try {
      await _controller.initialize();
      await _controller.setLooping(true);
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
      }
    } catch (e) {
      debugPrint('Error initializing video: $e');
    }
  }


  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _changeVolume(double value) {
    setState(() {
      _volume = value;
      _controller.setVolume(_volume);
    });
  }

  Future<void> _changeBrightness(double value) async {
    setState(() {
      _brightness = value;
    });
    try {
      await ScreenBrightness().setScreenBrightness(_brightness);
    } catch (e) {
      debugPrint('Error setting brightness: $e');
    }
  }

  void _toggleFullScreen() {
    if (_isFullScreen) {
      // Sortir du plein écran
      Navigator.of(context).pop();
    } else {
      // Entrer en plein écran
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => FullScreenVideoPlayer(
            controller: _controller,
            video: widget.video,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleControls,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Vidéo
            if (_isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                ),
              )
            else
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),

            // Overlay avec informations
            if (_showControls)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.video.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.video.description,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Barre de progression
                      if (_isInitialized)
                        VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: Theme.of(context).colorScheme.primary,
                            bufferedColor: Colors.white.withOpacity(0.3),
                            backgroundColor: Colors.white.withOpacity(0.2),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            // Bouton play/pause au centre
            if (_showControls && _isInitialized)
              Center(
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                ),
              ),

            // Contrôles à droite (Volume, Luminosité, Rotation)
            if (_showControls)
              Positioned(
                right: 12,
                bottom: 100,
                child: Column(
                  children: [
                    // Volume
                    _buildControlButton(
                      icon: _volume > 0 ? Icons.volume_up : Icons.volume_off,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => _buildVolumeDialog(),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    // Luminosité
                    _buildControlButton(
                      icon: Icons.brightness_6,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => _buildBrightnessDialog(),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    // Rotation écran
                    _buildControlButton(
                      icon: _isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                      onTap: _toggleFullScreen,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildVolumeDialog() {
    return AlertDialog(
      backgroundColor: Colors.black.withOpacity(0.8),
      title: const Row(
        children: [
          Icon(Icons.volume_up, color: Colors.white),
          SizedBox(width: 10),
          Text('Volume', style: TextStyle(color: Colors.white)),
        ],
      ),
      content: StatefulBuilder(
        builder: (context, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: _volume,
                min: 0.0,
                max: 1.0,
                activeColor: Theme.of(context).colorScheme.primary,
                inactiveColor: Colors.white.withOpacity(0.3),
                onChanged: (value) {
                  setDialogState(() {
                    _changeVolume(value);
                  });
                },
              ),
              Text(
                '${(_volume * 100).toInt()}%',
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBrightnessDialog() {
    return AlertDialog(
      backgroundColor: Colors.black.withOpacity(0.8),
      title: const Row(
        children: [
          Icon(Icons.brightness_6, color: Colors.white),
          SizedBox(width: 10),
          Text('Luminosité', style: TextStyle(color: Colors.white)),
        ],
      ),
      content: StatefulBuilder(
        builder: (context, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: _brightness,
                min: 0.0,
                max: 1.0,
                activeColor: Theme.of(context).colorScheme.primary,
                inactiveColor: Colors.white.withOpacity(0.3),
                onChanged: (value) {
                  setDialogState(() {
                    _changeBrightness(value);
                  });
                },
              ),
              Text(
                '${(_brightness * 100).toInt()}%',
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Widget pour le mode plein écran
class FullScreenVideoPlayer extends StatefulWidget {
  final VideoPlayerController controller;
  final VideoModel video;

  const FullScreenVideoPlayer({
    super.key,
    required this.controller,
    required this.video,
  });

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  bool _showControls = true;
  double _volume = 1.0;
  double _brightness = 0.5;

  @override
  void initState() {
    super.initState();
    // Passer en mode paysage
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _volume = widget.controller.value.volume;
  }

  @override
  void dispose() {
    // Revenir en mode portrait
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _togglePlayPause() {
    setState(() {
      if (widget.controller.value.isPlaying) {
        widget.controller.pause();
      } else {
        widget.controller.play();
      }
    });
  }

  void _changeVolume(double value) {
    setState(() {
      _volume = value;
      widget.controller.setVolume(_volume);
    });
  }

  Future<void> _changeBrightness(double value) async {
    setState(() {
      _brightness = value;
    });
    try {
      await ScreenBrightness().setScreenBrightness(_brightness);
    } catch (e) {
      debugPrint('Error setting brightness: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Vidéo en plein écran
            Center(
              child: AspectRatio(
                aspectRatio: widget.controller.value.aspectRatio,
                child: VideoPlayer(widget.controller),
              ),
            ),

            // Overlay avec informations
            if (_showControls)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.video.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.video.description,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Barre de progression
                      VideoProgressIndicator(
                        widget.controller,
                        allowScrubbing: true,
                        colors: VideoProgressColors(
                          playedColor: Theme.of(context).colorScheme.primary,
                          bufferedColor: Colors.white.withOpacity(0.3),
                          backgroundColor: Colors.white.withOpacity(0.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Bouton play/pause au centre
            if (_showControls)
              Center(
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                ),
              ),

            // Contrôles à droite
            if (_showControls)
              Positioned(
                right: 12,
                bottom: 100,
                child: Column(
                  children: [
                    // Volume
                    _buildControlButton(
                      icon: _volume > 0 ? Icons.volume_up : Icons.volume_off,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => _buildVolumeDialog(),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    // Luminosité
                    _buildControlButton(
                      icon: Icons.brightness_6,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => _buildBrightnessDialog(),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    // Sortir du plein écran
                    _buildControlButton(
                      icon: Icons.fullscreen_exit,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildVolumeDialog() {
    return AlertDialog(
      backgroundColor: Colors.black.withOpacity(0.8),
      title: const Row(
        children: [
          Icon(Icons.volume_up, color: Colors.white),
          SizedBox(width: 10),
          Text('Volume', style: TextStyle(color: Colors.white)),
        ],
      ),
      content: StatefulBuilder(
        builder: (context, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: _volume,
                min: 0.0,
                max: 1.0,
                activeColor: Theme.of(context).colorScheme.primary,
                inactiveColor: Colors.white.withOpacity(0.3),
                onChanged: (value) {
                  setDialogState(() {
                    _changeVolume(value);
                  });
                },
              ),
              Text(
                '${(_volume * 100).toInt()}%',
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBrightnessDialog() {
    return AlertDialog(
      backgroundColor: Colors.black.withOpacity(0.8),
      title: const Row(
        children: [
          Icon(Icons.brightness_6, color: Colors.white),
          SizedBox(width: 10),
          Text('Luminosité', style: TextStyle(color: Colors.white)),
        ],
      ),
      content: StatefulBuilder(
        builder: (context, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: _brightness,
                min: 0.0,
                max: 1.0,
                activeColor: Theme.of(context).colorScheme.primary,
                inactiveColor: Colors.white.withOpacity(0.3),
                onChanged: (value) {
                  setDialogState(() {
                    _changeBrightness(value);
                  });
                },
              ),
              Text(
                '${(_brightness * 100).toInt()}%',
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          );
        },
      ),
    );
  }
}
