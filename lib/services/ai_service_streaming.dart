import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io' show SocketException, HttpException;
import 'dart:async';
import '../config/backend_config.dart';

class AIServiceStreaming {
  String get baseUrl => BackendConfig.resolveBaseUrl();

  /// Envoie un message et reçoit la réponse complète (RAPIDE - sans streaming)
  Future<String> sendMessage(String prompt) async {
    final url = Uri.parse("$baseUrl/chat");

    try {
      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "prompt": prompt,
              "stream": false  // Désactiver le streaming pour réponse rapide
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data["response"];
      } else {
        throw HttpException(
          'Erreur API: ${response.statusCode}',
          uri: url,
        );
      }
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Erreur de connexion: ${e.message}');
      } else if (e is SocketException) {
        throw Exception('Erreur réseau: ${e.message}');
      } else if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai dépassé');
      } else {
        throw Exception('Erreur: $e');
      }
    }
  }

  /// Stream la réponse mot par mot (affichage progressif)
  Stream<String> sendMessageStream(String prompt) async* {
    final url = Uri.parse("$baseUrl/chat");

    try {
      final request = http.Request('POST', url);
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        "prompt": prompt,
        "stream": true  // Activer le streaming
      });

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      if (streamedResponse.statusCode == 200) {
        await for (var chunk in streamedResponse.stream.transform(utf8.decoder)) {
          // Parser les événements Server-Sent Events (SSE)
          final lines = chunk.split('\n');
          for (var line in lines) {
            if (line.startsWith('data: ')) {
              final jsonStr = line.substring(6);
              try {
                final data = jsonDecode(jsonStr);
                if (data['token'] != null) {
                  yield data['token'].toString();
                } else if (data['done'] == true) {
                  break;
                } else if (data['error'] != null) {
                  throw Exception(data['error']);
                }
              } catch (e) {
                // Ignorer les erreurs de parsing
              }
            }
          }
        }
      } else {
        throw HttpException(
          'Erreur API: ${streamedResponse.statusCode}',
          uri: url,
        );
      }
    } catch (e) {
      if (e is SocketException) {
        throw Exception('Erreur réseau: ${e.message}');
      } else if (e.toString().contains('TimeoutException')) {
        throw Exception('Délai dépassé');
      } else {
        throw Exception('Erreur: $e');
      }
    }
  }
}

