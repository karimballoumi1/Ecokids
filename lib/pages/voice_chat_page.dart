import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:sqlite_flutter_crud/services/voice_service.dart';
import 'package:sqlite_flutter_crud/services/local_model_service.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';
import 'dart:ui';

class VoiceChatPage extends StatefulWidget {
  const VoiceChatPage({super.key});

  @override
  State<VoiceChatPage> createState() => _VoiceChatPageState();
}

class _VoiceChatPageState extends State<VoiceChatPage> {
  late VoiceService _voiceService;
  late LocalModelService _modelService;
  bool _isProcessing = false;
  bool _isRestarting = false; // Prevent multiple concurrent restarts
  bool _useAgentMode = false; // Toggle for Browser Agent
  String _statusText = "";

  @override
  void initState() {
    super.initState();
    _voiceService = VoiceService();
    _voiceService.addListener(_onVoiceServiceChange);
    _startConversation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _modelService = Provider.of<LocalModelService>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    _voiceService.setLanguage(languageProvider.currentLanguage);
  }

  @override
  void dispose() {
    _voiceService.removeListener(_onVoiceServiceChange);
    _voiceService.stopListening();
    _voiceService.stopSpeaking();
    super.dispose();
  }

  Future<void> _startConversation() async {
    await _voiceService.initialize();
    
    // Set language based on provider
    if (mounted) {
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      await _voiceService.setLanguage(languageProvider.currentLanguage);
    }
    
    // Check if speech recognition is available
    bool sttAvailable = await _voiceService.initSpeech();
    if (!sttAvailable) {
      setState(() {
        _statusText = "Speech recognition not available";
      });
      return;
    }
    
    // Speak greeting
    setState(() {
      _statusText = "Greeting...";
    });
    
    String greeting = "Hello I'm EcoKids, tap the microphone when you're ready to speak";
    if (mounted) {
       final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
       if (languageProvider.currentLanguage == 'ar') {
         greeting = "مرحباً، أنا إيكوكيدز. الميكروفون جاهز لتتحدث معي";
       }
    }
    
    await _voiceService.speak(greeting);
    
    // After greeting, wait for user to tap mic button
    setState(() {
      _statusText = "Tap mic to speak";
    });
  }

  void _startListening() async {
    if (!mounted) return;
    
    print('🎤 Starting to listen...');
    setState(() {
      _statusText = "Listening...";
      _isProcessing = false;
    });

    await _voiceService.startListening(onResult: (text) {
      print('📝 Recognized text: $text');
    });
  }
  
  void _onVoiceServiceChange() async {
    if (!mounted) return;
    
    print('🔄 Voice service changed: listening=${_voiceService.isListening}, speaking=${_voiceService.isSpeaking}, processing=$_isProcessing, lastWords="${_voiceService.lastWords}"');
    
    // Only process when we have recognized words and we're not already processing
    if (!_voiceService.isListening && !_isProcessing && !_voiceService.isSpeaking) {
      if (_voiceService.lastWords.isNotEmpty) {
        print('✅ Processing user input: "${_voiceService.lastWords}"');
        _processInput(_voiceService.lastWords);
      } else {
        // No words captured - do NOT restart automatically
        // Let the user manually tap the mic button to speak again
        print('⏸️ No words captured - waiting for user to tap mic button...');
        setState(() {
          _statusText = "Tap mic to speak";
        });
      }
    }
  }

  Future<void> _processInput(String input) async {
    print('🤖 Processing input: "$input"');
    setState(() {
      _isProcessing = true;
      _statusText = "Thinking...";
    });

    try {
      print('📡 Sending message to AI model (streaming)...');
      String fullResponse = "";
      
      if (_useAgentMode) {
        // Agent mode uses non-streaming for now (complex steps)
        setState(() {
          _statusText = "Agent working on your task...";
        });
        final response = await _modelService.sendMessage(input, useAgent: true);
        fullResponse = response;
      } else {
        // Normal mode streaming
        await for (final token in _modelService.sendMessageStream(input)) {
          fullResponse += token;
          setState(() {
            _statusText = "Thinking: ${fullResponse.length > 30 ? '...' + fullResponse.substring(fullResponse.length - 27) : fullResponse}";
          });
        }
      }

      print('💬 AI Response complete: "$fullResponse"');
      setState(() {
        _statusText = "Speaking...";
      });
      
      print('🔊 Speaking response...');
      await _voiceService.speak(fullResponse);
      print('✅ Response complete, automatically restarting listener...');
      
      // Clear the last words
      _voiceService.clear();
      
      // Wait a moment after speaking, then automatically restart listening
      await Future.delayed(const Duration(milliseconds: 400));
      
    } catch (e) {
      print('❌ Error processing input: $e');
      print('❌ Backend URL was: ${_modelService.baseUrl}');
      setState(() {
        _statusText = "Error: Connection failed";
      });
      await _voiceService.speak("I'm sorry, I encountered an error. Please tap the microphone to try again.");
      await Future.delayed(const Duration(milliseconds: 800));
      _voiceService.clear();
      
      // On error, don't restart automatically - let user tap mic
      setState(() {
        _statusText = "Tap mic to speak";
      });
    } finally {
       setState(() {
        _isProcessing = false;
      });
       
       // Automatically restart listening after successful response (like Gemini)
       print('🔁 Auto-restarting listener for next question...');
       Future.delayed(const Duration(milliseconds: 500), () {
         if (mounted && !_voiceService.isListening && !_voiceService.isSpeaking && !_isProcessing) {
           _startListening();
         }
       });
    }
  }

  void _showBackendConfigDialog() {
    final controller = TextEditingController(text: _modelService.baseUrl);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Backend Configuration', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the URL of your local AI server:',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'http://192.168.1.X:8000',
                hintStyle: TextStyle(color: Colors.white30),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blueAccent),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Current: ',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            Text(
              _modelService.baseUrl,
              style: const TextStyle(color: Colors.blueAccent, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final url = controller.text.trim();
              if (url.isNotEmpty) {
                _modelService.persistBaseUrl(url);
                setState(() {}); // Refresh UI
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Backend URL updated to $url')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showTextInputDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Type your message', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Hello...',
            hintStyle: TextStyle(color: Colors.white30),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blueAccent),
            ),
          ),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              Navigator.pop(context);
              _processInput(value.trim());
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                Navigator.pop(context);
                _processInput(text);
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [

            // Center Orb Visualizer
            Center(
              child: AvatarGlow(
                animate: _voiceService.isListening || _voiceService.isSpeaking,
                glowColor: Colors.blueAccent,
                duration: const Duration(milliseconds: 2000),
                repeat: true,
                startDelay: const Duration(milliseconds: 100),
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white,
                        Colors.lightBlueAccent,
                        Colors.blue.shade900,
                      ],
                      stops: const [0.1, 0.4, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.6),
                        blurRadius: 60,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Status Text + Mode Buttons (Above "Tap mic to speak")
            Positioned(
              bottom: 130,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // MODE BUTTONS - Centered
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Agent Mode Toggle
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _useAgentMode = !_useAgentMode;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(_useAgentMode 
                                  ? "🌐 Browser Agent Mode ON" 
                                  : "💬 Normal Chat Mode"),
                                backgroundColor: _useAgentMode ? const Color(0xFF2E7D32) : const Color(0xFF424242),
                                duration: const Duration(seconds: 2),
                              )
                            );
                          },
                          borderRadius: BorderRadius.circular(25),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              color: _useAgentMode 
                                  ? const Color(0xFF1B5E20)
                                  : const Color(0xFF2D2D2D),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: _useAgentMode 
                                    ? const Color(0xFF4CAF50)
                                    : const Color(0xFF757575),
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _useAgentMode ? Icons.language : Icons.chat_bubble_outline,
                                  color: _useAgentMode 
                                      ? const Color(0xFF81C784)
                                      : Colors.white,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _useAgentMode ? "Agent" : "Chat",
                                  style: TextStyle(
                                    color: _useAgentMode 
                                        ? const Color(0xFF81C784) 
                                        : Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: 16),
                      
                      // Settings Button
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _showBackendConfigDialog,
                          borderRadius: BorderRadius.circular(25),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D2D2D),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF757575),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.settings,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Status Text
                  Text(
                    _statusText,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Bottom Controls
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Close Button (Left)
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E1E1E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 24),
                    ),
                  ),

                  // Mic Button (Center - Large)
                  GestureDetector(
                    onTap: () {
                       if (_voiceService.isListening) {
                        _voiceService.stopListening();
                      } else {
                        _startListening();
                      }
                    },
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: _voiceService.isListening ? Colors.redAccent : const Color(0xFF1E1E1E),
                        shape: BoxShape.circle,
                        boxShadow: [
                          if (_voiceService.isListening)
                            BoxShadow(
                              color: Colors.redAccent.withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                        ],
                        border: Border.all(
                          color: Colors.white24,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        _voiceService.isListening ? Icons.stop : Icons.mic,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),

                  // Keyboard Button (Right)
                  GestureDetector(
                    onTap: _showTextInputDialog,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E1E1E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.keyboard, color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
            ),
            
            // Debug Error Message
            if (_voiceService.error.isNotEmpty)
              Positioned(
                top: 80,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _voiceService.error,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
