import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

class VoiceService with ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isSpeechInitialized = false;
  bool _isTtsInitialized = false;
  bool _isStoppingListener = false; // Prevent concurrent stop operations
  String _text = '';
  String _lastWords = '';
  String _error = '';

  // Getters
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isInitialized => _isSpeechInitialized && _isTtsInitialized;
  String get text => _text;
  String get lastWords => _lastWords;
  String get error => _error;

  /// Initialize both TTS and Speech Recognition
  Future<void> initialize() async {
    await initializeTts();
    await initSpeech();
  }

  String _currentLocaleId = "en-US";

  /// Initialize Text-to-Speech
  Future<bool> initializeTts() async {
    if (_isTtsInitialized) return true;

    try {
      await _flutterTts.setLanguage(_currentLocaleId);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      await _flutterTts.awaitSpeakCompletion(true);

      _flutterTts.setStartHandler(() {
        debugPrint("TTS Started");
        _isSpeaking = true;
        notifyListeners();
      });

      _flutterTts.setCompletionHandler(() {
        debugPrint("TTS Completed");
        _isSpeaking = false;
        notifyListeners();
      });

      _flutterTts.setErrorHandler((msg) {
        debugPrint("TTS Error: $msg");
        _isSpeaking = false;
        _setError("TTS Error: $msg");
      });

      _flutterTts.setCancelHandler(() {
        debugPrint("TTS Cancelled");
        _isSpeaking = false;
        notifyListeners();
      });

      _isTtsInitialized = true;
      return true;
    } catch (e) {
      debugPrint("TTS Init Error: $e");
      _setError("Failed to initialize text-to-speech: $e");
      return false;
    }
  }

  /// Initialize Speech Recognition
  Future<bool> initSpeech() async {
    if (_isSpeechInitialized) return true;

    _clearError();
    
    // Request microphone permission
    var status = await Permission.microphone.status;
    if (!status.isGranted) {
      status = await Permission.microphone.request();
      if (!status.isGranted) {
        _setError('Microphone permission is required for voice input');
        return false;
      }
    }
    
    try {
      bool available = await _speech.initialize(
        onStatus: _handleSpeechStatus,
        onError: _handleSpeechError,
      );
      
      if (available) {
        _isSpeechInitialized = true;
        return true;
      } else {
        _setError('Speech recognition is not available on this device');
        return false;
      }
    } catch (e) {
      debugPrint('STT Init Error: $e');
      _setError('Failed to initialize speech recognition: $e');
      return false;
    }
  }

  /// Handle speech recognition status changes
  void _handleSpeechStatus(String status) {
    debugPrint('STT Status: $status');
    
    switch (status) {
      case 'listening':
        _isListening = true;
        break;
      case 'notListening':
      case 'done':
        _isListening = false;
        break;
    }
    notifyListeners();
  }

  /// Handle speech recognition errors
  void _handleSpeechError(dynamic errorNotification) {
    final errorMsg = errorNotification.toString();
    debugPrint('STT Error: $errorMsg');
    _isListening = false;
    
    // Handle different error types
    if (errorMsg.contains('error_speech_timeout') || errorMsg.contains('error_no_match')) {
      // These are normal user behavior, not errors
      debugPrint("STT Timeout/No Match - resetting");
    } else if (errorMsg.contains('error_busy')) {
      // Speech recognizer is already listening
      debugPrint("STT Busy - already listening");
    } else {
      _setError('Speech recognition error: $errorMsg');
    }
    notifyListeners();
  }

  /// Start listening for voice input
  Future<void> startListening({
    required Function(String) onResult,
    Duration? listenFor,
    Duration? pauseFor,
  }) async {
    // Prevent multiple simultaneous operations
    if (_isStoppingListener) {
      debugPrint("Stop operation in progress, waiting...");
      await Future.delayed(const Duration(milliseconds: 500));
    }

    // If already listening, don't start another session
    if (_isListening || _speech.isListening) {
      debugPrint("Already listening, ignoring start request");
      return;
    }

    _clearError();
    _lastWords = '';

    // Ensure speech is initialized
    if (!_isSpeechInitialized) {
      bool initialized = await initSpeech();
      if (!initialized) return;
    }

    // Force cleanup if the speech recognizer thinks it's still listening
    if (_speech.isListening) {
      debugPrint("Force stopping existing listener before starting new one");
      await _forceStopListening();
      await Future.delayed(const Duration(milliseconds: 500));
    }

    try {
      _isListening = true;
      notifyListeners();

      debugPrint("🎤 Starting speech recognition in $_currentLocaleId...");
      await _speech.listen(
        onResult: (val) {
          _lastWords = val.recognizedWords;
          debugPrint("📝 Partial result: $_lastWords (final: ${val.finalResult})");
          onResult(_lastWords);
          
          // Update listening state on final result
          if (val.finalResult) {
            debugPrint("✅ Got final result: $_lastWords");
            _isListening = false;
            notifyListeners();
          }
        },
        listenFor: listenFor ?? const Duration(seconds: 30),
        pauseFor: pauseFor ?? const Duration(seconds: 5),
        partialResults: true,
        localeId: _currentLocaleId,
        cancelOnError: false,
        listenMode: stt.ListenMode.confirmation,
      );
    } catch (e) {
      debugPrint("❌ Listen Error: $e");
      _isListening = false;
      _setError('Failed to start listening: $e');
    }
  }

  /// Listen for a single utterance and return the result as a Future
  Future<String> listen({Duration? listenFor}) async {
    final completer = Completer<String>();
    
    if (_isListening || _speech.isListening) {
      debugPrint("Already listening, returning empty");
      return ''; 
    }
    
    _clearError();
    _lastWords = '';

     if (!_isSpeechInitialized) {
      bool initialized = await initSpeech();
      if (!initialized) return '';
    }

    // Set up a timeout to complete the future if speech doesn't complete
    Timer? timeoutTimer;

    try {
      _isListening = true;
      notifyListeners();
      
      await _speech.listen(
        onResult: (val) {
          _lastWords = val.recognizedWords;
          // Notify listeners of partial results for UI updates
          notifyListeners();
          
          if (val.finalResult) {
            _isListening = false;
            timeoutTimer?.cancel();
            if (!completer.isCompleted) {
              debugPrint("STT Final Result: $_lastWords");
              completer.complete(_lastWords);
            }
            notifyListeners();
          }
        },
        listenFor: listenFor ?? const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: _currentLocaleId,
        cancelOnError: true,
        listenMode: stt.ListenMode.confirmation,
      );
      
      // Safety timeout in case finalResult is never called (e.g. error or silence)
      timeoutTimer = Timer(const Duration(seconds: 35), () {
        if (!completer.isCompleted) {
           debugPrint("STT Timeout - completing with: $_lastWords");
           _isListening = false;
           completer.complete(_lastWords);
           notifyListeners();
        }
      });
      
      return completer.future;

    } catch (e) {
      debugPrint("STT Listen Exception: $e");
      _isListening = false;
      timeoutTimer?.cancel();
      notifyListeners();
      return '';
    }
  }

  // ... (rest of the code)

  /// Set the language for TTS and STT
  Future<void> setLanguage(String languageCode) async {
    String localeId = _mapLanguageCode(languageCode);
    _currentLocaleId = localeId;
    debugPrint("🌐 Setting language to: $localeId");
    
    try {
      if (_isTtsInitialized) {
         await _flutterTts.setLanguage(localeId);
      }
    } catch (e) {
      debugPrint("Set language error: $e");
      _setError('Failed to set language: $e');
    }
  }

  /// Stop listening for voice input
  Future<void> stopListening() async {
    if (!_isListening && !_speech.isListening) return;
    
    _isStoppingListener = true;
    try {
      debugPrint("⏸️ Stopping speech recognition...");
      await _speech.stop();
      _isListening = false;
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Stop listening error: $e");
      _isListening = false;
      notifyListeners();
    } finally {
      _isStoppingListener = false;
    }
  }

  /// Force stop listening (internal method for cleanup)
  Future<void> _forceStopListening() async {
    _isStoppingListener = true;
    try {
      await _speech.stop();
      _isListening = false;
    } catch (e) {
      debugPrint("Force stop error (ignored): $e");
      _isListening = false;
    } finally {
      _isStoppingListener = false;
    }
  }

  /// Speak the given text
  Future<void> speak(String text) async {
    if (text.isEmpty) return;

    // Stop any ongoing speech
    if (_isSpeaking) {
      await stopSpeaking();
      await Future.delayed(const Duration(milliseconds: 100));
    }

    // Ensure TTS is initialized
    if (!_isTtsInitialized) {
      bool initialized = await initializeTts();
      if (!initialized) return;
    }

    try {
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint("Speak error: $e");
      _setError('Failed to speak: $e');
    }
  }

  /// Stop speaking
  Future<void> stopSpeaking() async {
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Stop speaking error: $e");
    }
  }



  /// Map simple language codes to locale IDs
  String _mapLanguageCode(String languageCode) {
    const languageMap = {
      'en': 'en-US',
      'ar': 'ar-SA',
      'fr': 'fr-FR',
      'es': 'es-ES',
      'de': 'de-DE',
      'it': 'it-IT',
      'ja': 'ja-JP',
      'zh': 'zh-CN',
    };
    
    return languageMap[languageCode.toLowerCase()] ?? 'en-US';
  }

  /// Clear text and last words
  void clear() {
    _lastWords = '';
    _text = '';
    notifyListeners();
  }

  /// Set error message
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    if (_error.isNotEmpty) {
      _error = '';
      notifyListeners();
    }
  }

  /// Dispose of resources
  @override
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
    super.dispose();
  }

  /// Check if microphone permission is granted
  Future<bool> hasPermission() async {
    return await Permission.microphone.isGranted;
  }

  /// Get available speech recognition locales
  Future<List<stt.LocaleName>> getLocales() async {
    if (!_isSpeechInitialized) return [];
    return await _speech.locales();
  }
}
