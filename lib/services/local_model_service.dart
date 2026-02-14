import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/backend_config.dart';

class LocalModelService with ChangeNotifier {
  LocalModelService({String? initialUrl})
      : _baseUrl = BackendConfig.resolveBaseUrl(initialUrl);

  String _baseUrl;

  String get baseUrl => _baseUrl;

  void updateBaseUrl(String? url) {
    _baseUrl = BackendConfig.resolveBaseUrl(url);
    notifyListeners();
  }

  Future<void> persistBaseUrl(String? url) async {
    await BackendConfig.persistBaseUrl(url);
    _baseUrl = BackendConfig.currentBaseUrl();
    notifyListeners();
  }

  Future<String> sendMessage(String message, {bool useAgent = false}) async {
    final endpoint = useAgent ? 'agent_chat' : 'chat';
    final url = Uri.parse("$_baseUrl/$endpoint");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'prompt': message,
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        // Fix: Use utf8.decode(response.bodyBytes) instead of response.body
        // response.body defaults to Latin-1 which causes encoding issues (e.g. Ã© instead of é)
        final decodedBody = utf8.decode(response.bodyBytes);
        final data = jsonDecode(decodedBody);
        return data['response']?.toString() ?? 'No response from model';
      } else {
        throw Exception('Failed to get response from local model: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error connecting to local model: $e');
    }
  }

  Stream<String> sendMessageStream(String message) async* {
    final url = Uri.parse("$_baseUrl/chat");
    
    try {
      final request = http.Request('POST', url);
      request.headers['Content-Type'] = 'application/json';
      request.headers['Accept'] = 'text/event-stream';
      request.headers['Cache-Control'] = 'no-cache';
      request.headers['Connection'] = 'keep-alive';
      request.body = jsonEncode({
        'prompt': message,
        'stream': true,
      });

      final response = await http.Client().send(request);
      
      if (response.statusCode != 200) {
        throw Exception('Failed to get response from local model: ${response.statusCode}');
      }

      final stream = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      await for (final chunk in stream) {
        if (chunk.startsWith('data: ')) {
          try {
            final data = jsonDecode(chunk.substring(6)) as Map<String, dynamic>;
            final token = data['token']?.toString() ?? '';
            if (token.isNotEmpty) {
              yield token;
            }
          } catch (e) {
            // Skip malformed JSON
            continue;
          }
        }
      }
    } catch (e) {
      throw Exception('Error in stream: $e');
    }
  }
}
