import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/providers/music_provider.dart';
import 'package:sqlite_flutter_crud/providers/theme_provider.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'dart:math' as math;
import 'dart:ui';

class MusicPlayerPage extends StatefulWidget {
  const MusicPlayerPage({super.key});

  @override
  State<MusicPlayerPage> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayerPage> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _backgroundController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    );
    
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
    
    // Initial fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MusicProvider>().fetchSongs();
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final musicProvider = context.watch<MusicProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final primaryColor = themeProvider.primaryColor;

    if (musicProvider.isPlaying) {
      if (!_rotationController.isAnimating) {
        _rotationController.repeat();
      }
    } else {
      if (_rotationController.isAnimating) {
        _rotationController.stop();
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          // 1. Dynamic Background Gradient
          AnimatedBuilder(
            animation: _backgroundController,
            builder: (context, child) {
              return Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primaryColor.withOpacity(0.9),
                          primaryColor.withBlue(150),
                          Colors.purple.withOpacity(0.8),
                        ],
                        stops: [
                          0.0,
                          0.5 + 0.2 * math.sin(_backgroundController.value * math.pi),
                          1.0,
                        ],
                      ),
                    ),
                  ),
                  CustomPaint(
                    size: Size.infinite,
                    painter: MusicBackgroundPainter(
                      animationValue: _backgroundController.value,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ],
              );
            },
          ),
          
          // 2. Glassmorphism Overlay
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(color: Colors.black.withOpacity(0.2)),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10), // Top spacing instead of app bar

                // Main Content (Disc & Controls)
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 15),
                          // Animated Disc with Premium Glow
                          Consumer<MusicProvider>(
                            builder: (context, music, child) {
                              return AvatarGlow(
                                animate: music.isPlaying,
                                glowColor: Colors.white,
                                duration: const Duration(milliseconds: 2000),
                                repeat: true,
                                child: AnimatedBuilder(
                                  animation: _rotationController,
                                  builder: (context, child) {
                                    return Transform.rotate(
                                      angle: _rotationController.value * 2 * math.pi,
                                      child: Container(
                                        width: 200, // Reduced from 250
                                        height: 200, // Reduced from 250
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.5),
                                              blurRadius: 30, // Reduced from 40
                                              spreadRadius: 2,
                                            ),
                                          ],
                                          image: const DecorationImage(
                                            image: AssetImage('lib/assets/images/music_disc.png'),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        child: Center(
                                          child: Container(
                                            width: 45, // Reduced from 55
                                            height: 45, // Reduced from 55
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: primaryColor,
                                              border: Border.all(color: Colors.white, width: 3), // Reduced from 4
                                              boxShadow: const [
                                                BoxShadow(color: Colors.black45, blurRadius: 10)
                                              ]
                                            ),
                                            child: const Icon(Icons.music_note, color: Colors.white, size: 24), // Reduced from 30
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 25), // Reduced from 40
                          // Music Info
                          Text(
                            musicProvider.currentSong?.title ?? "No Song Playing",
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20, // Reduced from 26
                              fontWeight: FontWeight.bold, 
                              color: Colors.white,
                              shadows: [Shadow(color: Colors.black26, blurRadius: 10)]
                            ),
                          ),
                          const SizedBox(height: 5), // Reduced from 8
                          Text(
                            musicProvider.currentSong?.artist ?? "Unknown Artist",
                            style: TextStyle(
                              fontSize: 15, // Reduced from 18
                              color: Colors.white.withOpacity(0.8),
                              fontStyle: FontStyle.italic
                            ),
                          ),
                          const SizedBox(height: 25), // Reduced from 40
                          // Progress Bar
                          ProgressBar(
                            progress: musicProvider.position,
                            total: musicProvider.duration,
                            progressBarColor: Colors.white,
                            baseBarColor: Colors.white.withOpacity(0.2),
                            thumbColor: Colors.white,
                            bufferedBarColor: Colors.white.withOpacity(0.1),
                            timeLabelTextStyle: const TextStyle(color: Colors.white, fontSize: 12), // Reduced font size
                            onSeek: (duration) {
                              musicProvider.seek(duration);
                            },
                          ),
                          const SizedBox(height: 20), // Reduced from 30
                          // Premium Controls
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildControlButton(
                                icon: Icons.skip_previous_rounded,
                                size: 30, // Reduced from 40
                                onTap: musicProvider.playPrevious,
                              ),
                              _buildMainPlayButton(
                                isPlaying: musicProvider.isPlaying,
                                onTap: musicProvider.pauseResume,
                                primaryColor: primaryColor,
                              ),
                              _buildControlButton(
                                icon: Icons.skip_next_rounded,
                                size: 30, // Reduced from 40
                                onTap: musicProvider.playNext,
                              ),
                            ],
                          ),
                          const SizedBox(height: 100), // Extra space for the sheet handle
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Draggable Glassmorphism Playlist
          DraggableScrollableSheet(
            initialChildSize: 0.12,
            minChildSize: 0.12,
            maxChildSize: 0.85,
            builder: (context, scrollController) {
              return ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40),
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.1),
                        width: 1.5,
                      ),
                    ),
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsets.zero,
                      children: [
                        const SizedBox(height: 12),
                        // Handle
                        Center(
                          child: Container(
                            width: 50,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Your Library",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22, 
                                      fontWeight: FontWeight.bold
                                    ),
                                  ),
                                  Text(
                                    "Up next: ${musicProvider.songs.length} Tracks",
                                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.shuffle, color: Colors.white70),
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ),
                        if (musicProvider.songs.isEmpty)
                          const SizedBox(
                            height: 200,
                            child: Center(child: Text("Scanning Library...", style: TextStyle(color: Colors.white70))),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: musicProvider.songs.length,
                            itemBuilder: (context, index) {
                              final song = musicProvider.songs[index];
                              bool isCurrent = musicProvider.currentIndex == index;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isCurrent ? primaryColor.withOpacity(0.4) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: ListTile(
                                  leading: QueryArtworkWidget(
                                    id: song.id,
                                    type: ArtworkType.AUDIO,
                                    nullArtworkWidget: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.music_note, color: Colors.white70),
                                    ),
                                  ),
                                  title: Text(
                                    song.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                      color: Colors.white,
                                    ),
                                  ),
                                  subtitle: Text(
                                    song.artist ?? "Unknown",
                                    style: TextStyle(color: Colors.white.withOpacity(0.6)),
                                  ),
                                  trailing: isCurrent && musicProvider.isPlaying
                                      ? const Icon(Icons.graphic_eq, color: Colors.white)
                                      : null,
                                  onTap: () => musicProvider.playSong(index),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({required IconData icon, required double size, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: size),
      ),
    );
  }

  Widget _buildMainPlayButton({required bool isPlaying, required VoidCallback onTap, required Color primaryColor}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: primaryColor,
          size: 50,
        ),
      ),
    );
  }
}

class MusicBackgroundPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  MusicBackgroundPainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final random = math.Random(42);
    for (int i = 0; i < 20; i++) {
      final x = random.nextDouble() * size.width;
      final y = (random.nextDouble() * size.height + animationValue * 100) % size.height;
      final radius = random.nextDouble() * 3 + 1;
      
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
    
    // Draw some flowing lines
    final linePaint = Paint()
      ..color = color.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path();
    for (int i = 0; i < 3; i++) {
      path.reset();
      double yOffset = size.height * (0.3 + i * 0.2);
      path.moveTo(0, yOffset + math.sin(animationValue * 2 * math.pi + i) * 20);
      
      for (double x = 0; x <= size.width; x += 10) {
        path.lineTo(x, yOffset + math.sin(x / 100 + animationValue * 2 * math.pi + i) * 30);
      }
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant MusicBackgroundPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

