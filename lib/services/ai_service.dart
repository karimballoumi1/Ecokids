import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'dart:io' show SocketException, HttpException;
import 'dart:async';
import 'package:http/http.dart' as http_client;

import '../config/backend_config.dart';

class AIService {
  final String? baseUrlOverride;

  AIService({this.baseUrlOverride});

  static void configureBaseUrl(String url) {
    BackendConfig.configureBaseUrl(url);
  }

  String get _baseUrl {
    return BackendConfig.resolveBaseUrl(baseUrlOverride);
  }

  /// Envoie un message avec streaming (token par token)
  Stream<String> sendMessageStream(String prompt) async* {
    final url = Uri.parse("$_baseUrl/chat");

    try {
      final request = http.Request('POST', url);
      request.headers['Content-Type'] = 'application/json';
      request.headers['Accept'] = 'text/event-stream';
      request.body = jsonEncode({
        "prompt": prompt,
        "stream": true,
      });

      final client = http_client.Client();
      final response = await client.send(request);

      if (response.statusCode == 200) {
        await for (var chunk in response.stream.transform(utf8.decoder)) {
          // Parser les événements SSE
          final lines = chunk.split('\n');
          for (var line in lines) {
            if (line.startsWith('data: ')) {
              final data = line.substring(6);
              if (data.trim().isEmpty) continue;
              
              try {
                final parsed = jsonDecode(data);
                if (parsed['token'] != null) {
                  yield parsed['token'] as String;
                } else if (parsed['done'] == true) {
                  break;
                } else if (parsed['error'] != null) {
                  throw Exception(parsed['error']);
                }
              } catch (e) {
                // Ignorer les erreurs de parsing JSON
                continue;
              }
            }
          }
        }
      } else {
        throw HttpException(
          'Erreur API: ${response.statusCode}',
          uri: url,
        );
      }
    } on TimeoutException {
      throw Exception('Délai de connexion dépassé');
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Erreur de connexion: ${e.message}');
      } else if (e is SocketException) {
        throw Exception('Erreur de connexion réseau: ${e.message}');
      } else {
        throw Exception('Erreur inattendue: $e');
      }
    }
  }

  /// Envoie un message sans streaming (mode classique)
  Future<String> sendMessage(String prompt) async {
    final url = Uri.parse("$_baseUrl/chat");

    try {
      final response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode({
              "prompt": prompt,
              "stream": false,
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        if (raw.trim().isEmpty) {
          throw Exception('Réponse vide du serveur');
        }
        final dynamic parsed = () {
          try {
            return jsonDecode(raw);
          } catch (_) {
            return raw;
          }
        }();

        if (parsed is String) {
          return parsed;
        }
        if (parsed is Map<String, dynamic>) {
          final m = parsed;
          // Direct fields
          final direct = <String?>[
            m['response'] as String?,
            m['message'] as String?,
            m['content'] as String?,
            m['reply'] as String?,
          ];
          for (final v in direct) {
            if (v != null && v.trim().isNotEmpty) return v;
          }

          // OpenAI-like choices
          if (m['choices'] is List) {
            final choices = m['choices'] as List;
            if (choices.isNotEmpty) {
              final first = choices.first;
              if (first is Map) {
                final msg = first['message'];
                if (msg is Map && msg['content'] is String) {
                  final s = msg['content'] as String;
                  if (s.trim().isNotEmpty) return s;
                }
                if (first['text'] is String) {
                  final s = first['text'] as String;
                  if (s.trim().isNotEmpty) return s;
                }
              }
            }
          }

          throw Exception('Format de réponse inattendu');
        }
        throw Exception('Type de réponse inattendu');
      } else {
        throw HttpException(
          'Erreur API: ${response.statusCode} - ${response.body}',
          uri: url,
        );
      }
    } on TimeoutException {
      throw Exception('Délai de connexion dépassé');
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Erreur de connexion: ${e.message}');
      } else if (e is SocketException) {
        throw Exception('Erreur de connexion réseau: ${e.message}');
      } else if (e is FormatException) {
        throw Exception('Erreur de format de réponse: $e');
      } else {
        throw Exception('Erreur inattendue: $e');
      }
    }
  }

  /// Envoie un message en mode ultra-rapide
  Future<String> sendMessageFast(String prompt) async {
    final url = Uri.parse("$_baseUrl/chat");

    try {
      final response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode({
              "prompt": prompt,
              "stream": false,
            }),
          )
          .timeout(const Duration(seconds: 15));  // Timeout plus court

      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        if (raw.trim().isEmpty) {
          throw Exception('Réponse vide du serveur');
        }
        final dynamic parsed = () {
          try {
            return jsonDecode(raw);
          } catch (_) {
            return raw;
          }
        }();

        if (parsed is String) {
          return parsed;
        }
        if (parsed is Map<String, dynamic>) {
          final m = parsed;
          // Direct fields
          final direct = <String?>[
            m['response'] as String?,
            m['message'] as String?,
            m['content'] as String?,
            m['reply'] as String?,
          ];
          for (final v in direct) {
            if (v != null && v.trim().isNotEmpty) return v;
          }

          // OpenAI-like choices
          if (m['choices'] is List) {
            final choices = m['choices'] as List;
            if (choices.isNotEmpty) {
              final first = choices.first;
              if (first is Map) {
                final msg = first['message'];
                if (msg is Map && msg['content'] is String) {
                  final s = msg['content'] as String;
                  if (s.trim().isNotEmpty) return s;
                }
                if (first['text'] is String) {
                  final s = first['text'] as String;
                  if (s.trim().isNotEmpty) return s;
                }
              }
            }
          }

          throw Exception('Format de réponse inattendu');
        }
        throw Exception('Type de réponse inattendu');
      } else {
        throw HttpException(
          'Erreur API: ${response.statusCode}',
          uri: url,
        );
      }
    } on TimeoutException {
      throw Exception('Délai de connexion dépassé');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<String> analyzeImage(
    Uint8List imageBytes, {
    String prompt = 'Décris cette image en détail',
  }) async {
    final url = Uri.parse("$_baseUrl/analyze_image");
    final b64 = base64Encode(imageBytes);

    try {
      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "image": b64,
              "prompt": "Voici une image. " + prompt,
            }),
          )
          .timeout(const Duration(seconds: 120));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data["response"] ?? "Aucune réponse valide reçue";
      } else {
        throw HttpException(
          'Erreur API: ${response.statusCode} - ${response.body}',
          uri: url,
        );
      }
    } on TimeoutException {
      throw Exception("Délai d'attente dépassé lors de l'analyse d'image");
    } on http.ClientException catch (e) {
      throw Exception('Erreur de connexion: ${e.message}');
    } on SocketException catch (e) {
      throw Exception('Erreur de connexion réseau: ${e.message}');
    } on FormatException catch (e) {
      throw Exception('Erreur de format de réponse: $e');
    }
  }
}
