import 'dart:convert';
import 'dart:async';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class LMStudioService {
  final String baseUrl = "http://192.168.56.1:1234/v1";

  Future<String> sendMessage(String prompt) async {
    final url = Uri.parse("$baseUrl/chat/completions");

    try {
      final response = await http
          .post(
            url,
            headers: {
              "Content-Type": "application/json",
            },
            body: jsonEncode({
              "model": "acegpt-7b-chat",
              "messages": [
                {"role": "user", "content": prompt}
              ]
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["choices"][0]["message"]["content"];
      } else {
        throw Exception("Erreur API LM Studio: ${response.body}");
      }
    } on TimeoutException {
      throw Exception("Délai dépassé lors de la connexion à $baseUrl");
    } catch (e) {
      throw Exception("Erreur réseau LM Studio: $e");
    }
  }

  Future<String> analyzeImage(Uint8List imageBytes, {String prompt = 'Décris cette plante avec son nom scientifique si possible.'}) async {
    final url = Uri.parse("$baseUrl/chat/completions");
    final b64 = base64Encode(imageBytes);
    final payload = {
      "model": "acegpt-7b-chat",
      "messages": [
        {
          "role": "user",
          "content": [
            {"type": "text", "text": prompt},
            {
              "type": "image_url",
              "image_url": {"url": "data:image/png;base64,$b64"}
            }
          ]
        }
      ]
    };

    try {
      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["choices"][0]["message"]["content"];
      } else {
        throw Exception("Erreur API LM Studio: ${response.body}");
      }
    } on TimeoutException {
      throw Exception("Délai dépassé lors de l'analyse d'image via $baseUrl");
    } catch (e) {
      throw Exception("Erreur réseau LM Studio: $e");
    }
  }
}
