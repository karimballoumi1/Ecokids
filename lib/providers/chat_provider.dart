import 'package:flutter/material.dart';

import '../config/backend_config.dart';

class ChatProvider extends ChangeNotifier {
  final List<Map<String, String>> _messages = [];
  bool _sending = false;
  bool _useStreaming = true;
  bool _shouldStop = false;
  String _currentLanguage = 'fr';
  String _currentBaseUrl = BackendConfig.currentBaseUrl();

  static const Map<String, String> _welcomeMessages = {
    'fr':
        'Bonjour ! Je suis votre assistant IA. Comment puis-je vous aider aujourd\'hui ?'
    ,
    'en':
        "Hello! I'm your AI assistant. How can I help you today?",
    'ar': 'مرحباً! أنا مساعدك الذكي. كيف يمكنني مساعدتك اليوم؟',
  };

  List<Map<String, String>> get messages => _messages;
  bool get sending => _sending;
  bool get useStreaming => _useStreaming;
  bool get shouldStop => _shouldStop;
  String get currentBaseUrl => _currentBaseUrl;

  ChatProvider() {
    // Message de bienvenue initial
    _messages.add({
      'role': 'assistant',
      'content': _welcomeMessages['fr']!,
    });
  }

  void updateLanguage(String languageCode) {
    if (languageCode.isEmpty) return;

    _currentLanguage = languageCode;
    final welcome =
        _welcomeMessages[_currentLanguage] ?? _welcomeMessages['fr']!;

    bool changed = false;
    if (_messages.isEmpty) {
      _messages.add({'role': 'assistant', 'content': welcome});
      changed = true;
    } else {
      final first = _messages.first;
      final isDefaultGreeting = first['role'] == 'assistant' &&
          _welcomeMessages.values.contains(first['content']);
      if (isDefaultGreeting && first['content'] != welcome) {
        _messages[0] = {'role': 'assistant', 'content': welcome};
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  void addMessage(String role, String content) {
    _messages.add({'role': role, 'content': content});
    notifyListeners();
  }

  void updateLastMessage(String content) {
    if (_messages.isNotEmpty) {
      _messages[_messages.length - 1] = {
        'role': 'assistant',
        'content': content
      };
      notifyListeners();
    }
  }

  void editMessage(int index, String newContent) {
    if (index >= 0 && index < _messages.length) {
      _messages[index] = {
        'role': _messages[index]['role']!,
        'content': newContent,
      };
      notifyListeners();
    }
  }

  void setSending(bool value) {
    _sending = value;
    if (!value) {
      _shouldStop = false; // Reset stop flag when not sending
    }
    notifyListeners();
  }

  void stopGeneration() {
    _shouldStop = true;
    notifyListeners();
  }

  void toggleStreaming() {
    _useStreaming = !_useStreaming;
    notifyListeners();
  }

  void setStreaming(bool enabled) {
    if (_useStreaming == enabled) return;
    _useStreaming = enabled;
    notifyListeners();
  }

  Future<void> updateBaseUrl(String? url) async {
    await BackendConfig.persistBaseUrl(url);
    final next = BackendConfig.currentBaseUrl();
    if (next != _currentBaseUrl) {
      _currentBaseUrl = next;
      notifyListeners();
    }
  }

  void clearMessages() {
    if (!_sending) {
      final welcome =
          _welcomeMessages[_currentLanguage] ?? _welcomeMessages['fr']!;
      _messages
        ..clear()
        ..add({'role': 'assistant', 'content': welcome});
      notifyListeners();
    }
  }
}
