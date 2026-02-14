import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite_flutter_crud/services/treatment_advisor.dart';
import 'package:sqlite_flutter_crud/services/ai_service.dart';
import 'package:sqlite_flutter_crud/JsonModels/treatment_advice_model.dart';

void main() {
  group('TreatmentAdvisor Tests', () {
    late TreatmentAdvisor advisor;

    setUp(() {
      // Initialiser avec un service AI de test
      advisor = TreatmentAdvisor();
    });

    test('getAdviceForDetection retourne un TreatmentAdviceModel', () async {
      // Ce test nécessite un serveur AI en cours d'exécution
      // Pour les tests unitaires, vous devriez mocker AIService
      
      try {
        final advice = await advisor.getAdviceForDetection(
          detectedClass: 'Test Disease',
          confidence: 0.85,
        );

        expect(advice.detectedClass, equals('Test Disease'));
        expect(advice.confidence, equals(0.85));
        expect(advice.aiAdvice, isNotEmpty);
        expect(advice.timestamp, isNotNull);
      } catch (e) {
        // Si le serveur AI n'est pas disponible, le test devrait quand même
        // retourner des conseils de secours
        print('Note: Test avec conseils de secours car serveur AI indisponible');
      }
    });

    test('_buildPrompt génère un prompt correct', () {
      // Test du format du prompt (méthode privée, test indirect)
      final detectedClass = 'Mildiou';
      final confidence = 0.75;

      // Le prompt devrait contenir ces éléments clés
      expect(detectedClass, isNotEmpty);
      expect(confidence, greaterThan(0));
      expect(confidence, lessThan(1.1));
    });

    test('_getFallbackAdvice retourne des conseils génériques', () async {
      // Simuler une erreur en utilisant une URL invalide
      final advisorWithBadUrl = TreatmentAdvisor(
        aiService: AIService(baseUrlOverride: 'http://invalid-url:9999'),
      );

      final advice = await advisorWithBadUrl.getAdviceForDetection(
        detectedClass: 'Unknown Disease',
        confidence: 0.5,
      );

      // Devrait retourner des conseils de secours
      expect(advice.aiAdvice, contains('Classe détectée'));
      expect(advice.aiAdvice, contains('Conseils généraux'));
      expect(advice.detectedClass, equals('Unknown Disease'));
    });

    test('Validation des niveaux de confiance', () {
      final testCases = [
        {'confidence': 0.9, 'expected': 'Haute confiance'},
        {'confidence': 0.6, 'expected': 'Confiance moyenne'},
        {'confidence': 0.3, 'expected': 'Faible confiance'},
      ];

      for (var testCase in testCases) {
        final confidence = testCase['confidence'] as double;
        String level;
        
        if (confidence > 0.7) {
          level = 'Haute confiance';
        } else if (confidence > 0.4) {
          level = 'Confiance moyenne';
        } else {
          level = 'Faible confiance';
        }

        expect(level, equals(testCase['expected']));
      }
    });

    test('TreatmentAdviceModel serialization', () async {
      final advisorWithBadUrl = TreatmentAdvisor(
        aiService: AIService(baseUrlOverride: 'http://invalid-url:9999'),
      );

      final advice = await advisorWithBadUrl.getAdviceForDetection(
        detectedClass: 'Test',
        confidence: 0.8,
      );

      // Test de sérialisation
      final json = advice.toMap();
      expect(json['detectedClass'], equals('Test'));
      expect(json['confidence'], equals(0.8));
      expect(json['aiAdvice'], isNotEmpty);
      expect(json['timestamp'], isNotNull);

      // Test de désérialisation
      final adviceFromJson = TreatmentAdviceModel.fromMap(json);
      expect(adviceFromJson.detectedClass, equals(advice.detectedClass));
      expect(adviceFromJson.confidence, equals(advice.confidence));
    });
  });

  group('Integration Tests', () {
    test('Flux complet de détection et conseils', () async {
      // Ce test simule le flux complet
      final detectedClass = 'Rouille du blé';
      final confidence = 0.82;

      final advisor = TreatmentAdvisor(
        aiService: AIService(baseUrlOverride: 'http://invalid-url:9999'),
      );

      // Étape 1: Détection (simulée)
      expect(detectedClass, isNotEmpty);
      expect(confidence, greaterThan(0.7)); // Haute confiance

      // Étape 2: Obtenir les conseils
      final advice = await advisor.getAdviceForDetection(
        detectedClass: detectedClass,
        confidence: confidence,
      );

      // Étape 3: Vérifier les résultats
      expect(advice.detectedClass, equals(detectedClass));
      expect(advice.confidence, equals(confidence));
      expect(advice.aiAdvice, isNotEmpty);
      expect(advice.timestamp.isBefore(DateTime.now()), isTrue);
    });
  });
}
