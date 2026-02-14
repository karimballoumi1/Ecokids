import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class TreeStateAnalyzer {
  final String _apiKey;
  final String _modelName;
  final String _apiVersion;
  final String _baseUrl;

  TreeStateAnalyzer({
    required String apiKey,
    required String modelName,
    required String apiVersion,
    String baseUrl = 'https://generativelanguage.googleapis.com',
  })  : _apiKey = apiKey,
        _modelName = modelName,
        _apiVersion = apiVersion,
        _baseUrl = baseUrl;

  Future<Map<String, dynamic>> analyzeTreeState({
    required String imagePath,
    String? previousStateId,
    String? language = 'en',
  }) async {
    try {
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      // Get language-specific prompts
      final prompt = _getAnalysisPrompt(language ?? 'en');

      final uri = Uri.parse(
        '$_baseUrl/v1beta/models/$_modelName:generateContent?key=$_apiKey');
      
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt},
                {
                  'inlineData': {
                    'mimeType': 'image/jpeg',
                    'data': base64Image,
                  }
                }
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.4,
            'topK': 32,
            'topP': 1,
            'maxOutputTokens': 4096,
          },
        }),
      );

      print('API Response Status: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Log the full response for debugging
        print('API Response Data: $responseData');
        
        // Handle the response format for Gemini API
        final candidates = responseData['candidates'];
        if (candidates == null || candidates.isEmpty) {
          return {
            'success': false,
            'error': 'No candidates in API response',
            'rawResponse': response.body,
          };
        }
        
        final content = candidates[0]['content'];
        if (content == null) {
          return {
            'success': false,
            'error': 'No content in API response',
            'rawResponse': response.body,
          };
        }
        
        final parts = content['parts'];
        if (parts == null || parts.isEmpty) {
          return {
            'success': false,
            'error': 'No parts in API response',
            'rawResponse': response.body,
          };
        }
        
        final textResponse = parts[0]['text'] ?? '{}';
        print('Extracted text response: $textResponse');

        // Try to extract JSON from the response
        String jsonString = textResponse;
        try {
          // Look for JSON object in the response
          final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(textResponse);
          if (jsonMatch != null) {
            jsonString = jsonMatch.group(0)!;
          }
          final result = jsonDecode(jsonString);

          final healthMetrics = {
            'healthStatus': result['healthStatus'] ?? 'unknown',
            'healthScore': result['healthScore'] ?? 0,
            'issues': result['issues'] ?? [],
            'recommendations': result['recommendations'] ?? [],
          };

          return {
            'success': true,
            'treeType': result['treeType'] ?? 'Unknown',
            'healthMetrics': healthMetrics,
            'analysis': textResponse,
          };
        } catch (e) {
          // If JSON parsing fails, create a basic response
          return {
            'success': true,
            'treeType': 'Unknown',
            'healthMetrics': {
              'healthStatus': 'fair',
              'healthScore': 50,
              'issues': [],
              'recommendations': [textResponse],
            },
            'analysis': textResponse,
          };
        }
      } else {
        return {
          'success': false,
          'error': 'API request failed with status ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to analyze tree state: $e',
      };
    }
  }

  Future<String> getTreeCareAdvice(Map<String, dynamic> analysis,
      {String? language = 'en'}) async {
    try {
      final prompt = _getAdvicePrompt(analysis, language!);

      final response = await http.post(
        Uri.parse(
            '$_baseUrl/v$_apiVersion/models/$_modelName:generateContent?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt},
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['candidates']?[0]['content']['parts'][0]['text'] ??
            'No specific advice available.';
      } else {
        return 'Failed to get advice. Status code: ${response.statusCode}';
      }
    } catch (e) {
      return 'Could not generate advice: $e';
    }
  }

  String _getAnalysisPrompt(String language) {
    switch (language) {
      case 'ar':
        return '''
حلل صورة الشجرة هذه وقدم تقييمًا مفصلاً لصحتها.
ضع في الاعتبار الجوانب التالية:
- لون وحالة الأوراق
- صحة الجذع
- بنية الأغصان
- علامات الأمراض أو الآفات
- الحيوية العامة

مهم: يجب أن تُرجع كائن JSON صالحًا فقط. لا يوجد نص إضافي قبل أو بعد JSON. استخدم هذا الهيكل الدقيق:
{
  "treeType": "[نوع أو صنف الشجرة]",
  "healthStatus": "[ممتاز/جيد/معتدل/ضعيف]",
  "healthScore": [رقم بين 0-100],
  "issues": [
    {
      "type": "[مرض/آفة/بيئي]",
      "severity": "[منخفض/متوسط/عالي]",
      "description": "[وصف مفصل]"
    }
  ],
  "recommendations": [
    "[قائمة توصيات الرعاية]"
  ]
}
''';
      case 'fr':
        return '''
Analysez cette image d'arbre et fournissez une évaluation détaillée de sa santé.
Considérez les aspects suivants :
- Couleur et état des feuilles
- Santé du tronc
- Structure des branches
- Signes de maladie ou de ravageurs
- Vitalité générale

IMPORTANT : Vous devez retourner UNIQUEMENT un objet JSON valide. Pas de texte supplémentaire avant ou après le JSON. Utilisez cette structure exacte :
{
  "treeType": "[espèce ou type d'arbre]",
  "healthStatus": "[excellent/bon/moyen/pauvre]",
  "healthScore": [nombre entre 0-100],
  "issues": [
    {
      "type": "[maladie/ravageur/environnemental]",
      "severity": "[faible/moyen/élevé]",
      "description": "[description détaillée]"
    }
  ],
  "recommendations": [
    "[liste des recommandations de soins]"
  ]
}
''';
      default: // English
        return '''
Analyze this tree image and provide a detailed health assessment.
Consider the following aspects:
- Leaf color and condition
- Trunk health
- Branch structure
- Signs of disease or pests
- Overall vitality

IMPORTANT: You must return ONLY a valid JSON object. No additional text before or after the JSON. Use this exact structure:
{
  "treeType": "[species or type of tree]",
  "healthStatus": "[excellent/good/fair/poor]",
  "healthScore": [number between 0-100],
  "issues": [
    {
      "type": "[disease/pest/environmental]",
      "severity": "[low/medium/high]",
      "description": "[detailed description]"
    }
  ],
  "recommendations": [
    "[list of care recommendations]"
  ]
}
''';
    }
  }

  String _getAdvicePrompt(Map<String, dynamic> analysis, String language) {
    switch (language) {
      case 'ar':
        return '''
بناءً على تقييم صحة الشجرة التالي، قدم نصائح رعاية مفصلة:

${jsonEncode(analysis)}

يرجى تقديم نصائح محددة وقابلة للتنفيذ لتحسين صحة الشجرة. يجب أن تكون الإجابة باللغة العربية.
''';
      case 'fr':
        return '''
Basé sur l'évaluation de santé de l'arbre suivante, fournissez des conseils de soins détaillés :

${jsonEncode(analysis)}

Veuillez fournir des conseils spécifiques et actionnables pour améliorer la santé de l'arbre. La réponse doit être en français.
''';
      default: // English
        return '''
Based on the following tree health assessment, provide detailed care advice:

${jsonEncode(analysis)}

Please provide specific, actionable advice for improving the tree's health. The response should be in English.
''';
    }
  }
}
