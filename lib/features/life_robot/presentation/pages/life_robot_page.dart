import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../../providers/language_provider.dart';
import '../providers/robot_provider.dart';
import '../widgets/robot_button.dart';
import '../widgets/chat_bubble.dart';
import '../../../../services/voice_service.dart';

/// Main page for Life Robot - Voice-based RAG chatbot
class LifeRobotPage extends StatefulWidget {
  final String geminiApiKey;

  const LifeRobotPage({
    Key? key,
    required this.geminiApiKey,
  }) : super(key: key);

  @override
  State<LifeRobotPage> createState() => _LifeRobotPageState();
}

class _LifeRobotPageState extends State<LifeRobotPage>
    with SingleTickerProviderStateMixin {
  late VoiceService _voiceService;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _floatAnimation; // Floating movement
  late Animation<double> _rotationAnimation; // Slight tilt
  
  bool _isListening = false;
  String _currentTranscript = '';
  // Toggle between Robot View (false) and Chat View (true)
  bool _showChatView = false;
  // Robot image path

  @override
  void initState() {
    super.initState();

    // Initialize voice service
    _voiceService = VoiceService();
    _initializeVoiceService();

    // Initialize RAG service if not already initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<RobotProvider>();
      if (!provider.isInitialized) {
        provider.initialize(widget.geminiApiKey);
      }
    });

    // Initialize Animation for Robot breathing/talking effect
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2), // Breathing speed
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _floatAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -0.05), // Moves up slightly
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _rotationAnimation = Tween<double>(begin: -0.02, end: 0.02).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initializeVoiceService() async {
    await _voiceService.initialize();
  }

  @override
  void dispose() {
    _voiceService.dispose();
    _animationController.dispose();
    super.dispose();
  }

  /// Handle voice input - listen and process
  Future<void> _handleVoiceInput() async {
    if (_isListening) {
      // Stop listening
      await _voiceService.stopListening();
      setState(() => _isListening = false);
      return;
    }

    // Set language for speech recognition
    final languageProvider = context.read<LanguageProvider>();
    await _voiceService.setLanguage(languageProvider.currentLanguage);

    // Start listening
    setState(() {
      _isListening = true;
      _currentTranscript = '';
    });
    
    // Faster animation when listening
    _animationController.duration = const Duration(milliseconds: 500);
    _animationController.repeat(reverse: true);

    try {
      final transcript = await _voiceService.listen();

      if (transcript.isNotEmpty) {
        setState(() => _currentTranscript = transcript);

        // Process the query
        await _processQuery(transcript);
      }
    } catch (e) {
      _showError('Voice input failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isListening = false;
        });
        // Return to normal breathing animation
        if (!context.read<RobotProvider>().isThinking) {
             _animationController.duration = const Duration(seconds: 2);
             _animationController.repeat(reverse: true);
        }
      }
    }
  }

  // Robot image paths
  static const String robotAssetPath = 'lib/assets/images/robot_avatar.png';
  static const String robotTalkingPath = 'lib/assets/images/robot_talking.png';
  static const String robotThinkingPath = 'lib/assets/images/robot_thinking.png';

  bool _isSpeaking = false;

  /// Process user query and speak response
  Future<void> _processQuery(String query) async {
    final provider = context.read<RobotProvider>();

    try {
      // Faster animation when thinking
      _animationController.duration = const Duration(milliseconds: 300);
      _animationController.repeat(reverse: true);

      // Use current language for query context
      final languageProvider = context.read<LanguageProvider>();
      final languageCode = languageProvider.currentLanguage;

      final response = await provider.query(query, languageCode: languageCode);
      
      // Stop "thinking" fast animation
      _animationController.duration = const Duration(seconds: 1);
      _animationController.repeat(reverse: true);

      // Speak - Set speaking state
      if (mounted) {
        setState(() {
            _isSpeaking = true;
        });
      }

      // Speak the response in the correct language
      await _voiceService.setLanguage(languageCode);
      await _voiceService.speak(response);
      
    } catch (e) {
      _showError('Failed to process query: $e');
    } finally {
        if (mounted) {
            setState(() {
                _isSpeaking = false;
            });
            // Return to normal breathing
            _animationController.duration = const Duration(seconds: 2);
            _animationController.repeat(reverse: true);
        }
    }
  }

  /// Pick and upload PDF document
  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        await context.read<RobotProvider>().updateDocument(file);
      }
    } catch (e) {
      _showError('Failed to pick document: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch provider to rebuild on state changes
    final provider = context.watch<RobotProvider>();
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Life Robot',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          // Toggle View Button (Chat vs Robot)
          IconButton(
            icon: Icon(_showChatView ? Icons.smart_toy : Icons.chat_bubble),
            onPressed: () {
              setState(() {
                _showChatView = !_showChatView;
              });
            },
            tooltip: _showChatView ? 'Show Robot' : 'Show Chat',
          ),
          // Update Document Button
          Consumer<RobotProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: Icon(
                  Icons.upload_file,
                  color: provider.hasDocument ? Colors.greenAccent : Colors.redAccent,
                ),
                onPressed: _pickDocument,
                tooltip: provider.hasDocument ? 'Document Loaded' : 'Upload PDF',
              );
            },
          ),
          // Clear History
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              context.read<RobotProvider>().clearChatHistory();
            },
            tooltip: 'Clear Chat',
          ),
        ],
      ),
      body: Consumer<RobotProvider>(
        builder: (context, provider, child) {
          if (!provider.isInitialized) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.isProcessingDocument) {
            return _buildProcessingIndicator(provider);
          }

          return Stack(
            children: [
              // Main Content
              Column(
                children: [
                   // Status Banner
                  if (!provider.hasDocument)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      color: Colors.orange.withOpacity(0.2),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Please upload a PDF document first.',
                              style: TextStyle(color: Colors.orange, fontSize: 13),
                            ),
                          ),
                          TextButton(
                            onPressed: _pickDocument,
                            child: const Text('Upload'),
                          ),
                        ],
                      ),
                    ),
                    
                  // Robot View or Chat View
                  Expanded(
                    child: _showChatView
                        ? _buildChatView(provider.chatHistory)
                        : _buildRobotView(provider),
                  ),
                ],
              ),
              
              // Bottom Controls (Always visible in Robot View, or hidden in Chat View if preferred)
              if (!_showChatView)
                Positioned(
                    bottom: 30,
                    left: 0,
                    right: 0,
                    child: Center(
                        child: RobotButton(
                            isListening: _isListening,
                            isThinking: provider.isThinking,
                            onPressed: _handleVoiceInput,
                        ),
                    ),
                ),
                
              if (!_showChatView)
                 Positioned(
                    bottom: 110,
                    left: 0,
                    right: 0,
                     child: _buildTranscriptOverlay(),
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRobotView(RobotProvider provider) {
    String currentImage = robotAssetPath;
    Color viewportColor = Colors.white; // Default for idle image (white bg)
    Color glowColor = Colors.blue.withOpacity(0.3);
    
    if (provider.isThinking) {
        currentImage = robotThinkingPath;
        viewportColor = Colors.white; 
        glowColor = Colors.purple.withOpacity(0.5);
    } else if (_isSpeaking) {
        currentImage = robotTalkingPath;
        viewportColor = Colors.white;
        glowColor = Colors.blue.withOpacity(0.5);
    } else if (_isListening) {
        currentImage = robotThinkingPath; 
        viewportColor = Colors.white;
        glowColor = Colors.red.withOpacity(0.5);
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
           // Animated Robot
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FractionalTranslation(
                  translation: _floatAnimation.value,
                  child: Transform.rotate(
                    angle: _rotationAnimation.value,
                    child: Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Container(
                        height: 280,
                        width: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                              color: (provider.isThinking || _isSpeaking) 
                                  ? Colors.blueAccent.withOpacity(0.5) 
                                  : Colors.grey.withOpacity(0.1),
                              width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: glowColor,
                              blurRadius: 40,
                              spreadRadius: 5,
                            )
                          ]
                        ),
                        child: ClipOval(
                            child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Image.asset(
                                  currentImage,
                                  gaplessPlayback: true,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                     return const Icon(Icons.smart_toy, size: 100, color: Colors.grey);
                                  },
                                ),
                            ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
           const SizedBox(height: 60), // Reduced space
           // Optional: State Text indicator
           if (provider.isThinking)
               const Text("Thinking...", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
           if (_isSpeaking)
               const Text("Speaking...", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
           if (_isListening)
               const Text("Listening...", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
             
           const SizedBox(height: 40),
        ],
      ),
    );
  }
  
  Widget _buildChatView(List chatHistory) {
      if (chatHistory.isEmpty) {
          return const Center(
              child: Text(
                  'No conversation yet.\nSwitch to Robot view to start!',
                   textAlign: TextAlign.center,
                   style: TextStyle(color: Colors.grey),
              ),
          );
      }
      return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100, top: 16, left: 16, right: 16),
          itemCount: chatHistory.length,
          itemBuilder: (context, index) {
            final message = chatHistory[index];
            return ChatBubble(
              message: message.content,
              isUser: message.isUser,
              timestamp: message.timestamp,
            );
          },
      );
  }

  Widget _buildTranscriptOverlay() {
      if (!_isListening && _currentTranscript.isEmpty) return const SizedBox.shrink();
      
      return Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.blue.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ]
            ),
            child: Text(
              _isListening ? 'Listening...' : _currentTranscript,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      );
  }

  Widget _buildProcessingIndicator(RobotProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              provider.processingStatus,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: provider.processingProgress,
              backgroundColor: Colors.black12,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            ),
            const SizedBox(height: 8),
            Text(
              '${(provider.processingProgress * 100).toInt()}%',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

