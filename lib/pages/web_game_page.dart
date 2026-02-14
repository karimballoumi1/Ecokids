import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Page pour afficher un jeu HTML5 de GameDistribution
class WebGamePage extends StatefulWidget {
  final String gameUrl;
  final String gameTitle;
  final Color themeColor;

  const WebGamePage({
    super.key,
    required this.gameUrl,
    required this.gameTitle,
    this.themeColor = const Color(0xFF9C27B0),
  });

  @override
  State<WebGamePage> createState() => _WebGamePageState();
}

class _WebGamePageState extends State<WebGamePage> with SingleTickerProviderStateMixin {
  late final WebViewController _controller;
  bool _showLoading = true;
  double _loadingProgress = 0;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    
    _animController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    // Permettre toutes les orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    
    // Cacher la barre système pour une immersion totale
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _initWebView();
    
    // Auto-hide loading après 8 secondes
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted && _showLoading) {
        setState(() => _showLoading = false);
      }
    });
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                _loadingProgress = progress / 100;
              });
            }
          },
          onPageFinished: (String url) {
            debugPrint('Page finished: $url');
            // Cache le loading 2 secondes après le chargement
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) setState(() => _showLoading = false);
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.gameUrl));
  }

  @override
  void dispose() {
    _animController.dispose();
    
    // Restaurer les orientations par défaut (si nécessaire, sinon laisser libre)
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    
    // Restaurer la barre système
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // WebView du jeu (toujours visible en arrière-plan)
          WebViewWidget(controller: _controller),
          
          // Overlay de chargement
          if (_showLoading)
            GestureDetector(
              onTap: () => setState(() => _showLoading = false),
              child: Container(
                color: Colors.black.withOpacity(0.9),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo animé
                      AnimatedBuilder(
                        animation: _animController,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _animController.value * 2 * 3.14159,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: widget.themeColor.withOpacity(0.2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: widget.themeColor,
                                  width: 3,
                                ),
                              ),
                              child: Icon(
                                Icons.sports_esports,
                                size: 50,
                                color: widget.themeColor,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      Text(
                        widget.gameTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Loading game... ${(_loadingProgress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Barre de progression
                      SizedBox(
                        width: 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _loadingProgress,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(widget.themeColor),
                            minHeight: 8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Bouton Skip
                      ElevatedButton.icon(
                        onPressed: () => setState(() => _showLoading = false),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Tap to Play'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.themeColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'or tap anywhere to skip',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          
          // Bouton de retour (toujours visible)
          Positioned(
            top: 16,
            left: 16,
            child: SafeArea(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
