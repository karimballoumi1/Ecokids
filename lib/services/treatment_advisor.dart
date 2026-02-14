import 'ai_service.dart';
import '../JsonModels/treatment_advice_model.dart';

enum _TreeCondition { needsWater, needsSun, healthy }

class TreatmentAdvisor {
  final AIService _aiService;
  final String? language;

  TreatmentAdvisor({AIService? aiService, this.language})
      : _aiService = aiService ?? AIService();

  /// Génère des conseils personnalisés basés sur la classe détectée
  Future<TreatmentAdviceModel> getAdviceForDetection({
    required String detectedClass,
    required double confidence,
    Map<String, dynamic>? analysisData,
  }) async {
    final condition = _detectCondition(detectedClass, analysisData);

    // Créer un prompt détaillé pour l'IA
    final prompt = _buildPrompt(
      detectedClass,
      confidence,
      analysisData,
      condition,
    );

    try {
      // Obtenir les conseils de l'IA
      final aiResponse = await _aiService.sendMessage(prompt);

      return TreatmentAdviceModel(
        detectedClass: detectedClass,
        confidence: confidence,
        aiAdvice: aiResponse,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      // En cas d'erreur, retourner des conseils génériques
      return TreatmentAdviceModel(
        detectedClass: detectedClass,
        confidence: confidence,
        aiAdvice: _getFallbackAdvice(
          detectedClass,
          analysisData,
          condition,
        ),
        timestamp: DateTime.now(),
      );
    }
  }

  /// Construit un prompt détaillé pour l'IA
  String _buildPrompt(
    String detectedClass,
    double confidence,
    Map<String, dynamic>? analysisData,
    _TreeCondition condition,
  ) {
    final lang = language ?? 'ar';
    final contextSection = _buildContextSection(lang, analysisData);
    final conditionLabel = _conditionLabel(condition, lang);
    final conditionGuidance = _conditionPromptGuidance(condition, lang);
    final contextBlock = contextSection.isEmpty ? '' : '$contextSection\n\n';

    if (lang == 'fr') {
      return '''
Tu es un expert en agriculture et en santé des plantes.

J'ai scanné une plante et mon système de détection a identifié: "$detectedClass"
Niveau de confiance de la détection: ${(confidence * 100).toStringAsFixed(1)}%

Condition détectée : $conditionLabel

$contextBlock$conditionGuidance

Fournis-moi des conseils détaillés et pratiques sur:
1. 🔍 Identification: Confirme ce que représente cette classe détectée
2. 📋 Symptômes: Quels sont les signes caractéristiques à observer
3. 💊 Traitement recommandé: Solutions biologiques et chimiques si nécessaire
4. 🛡️ Prévention: Comment éviter ce problème à l'avenir
5. ⚠️ Précautions: Points importants à surveiller

Sois concis mais complet. Utilise des emojis pour rendre la lecture agréable. Écris en français.
''';
    } else if (lang == 'en') {
      return '''
You are an expert in agriculture and plant health.

I scanned a plant and my detection system identified: "$detectedClass"
Detection confidence level: ${(confidence * 100).toStringAsFixed(1)}%

Detected condition: $conditionLabel

$contextBlock$conditionGuidance

Provide me with detailed and practical advice on:
1. 🔍 Identification: Confirm what this detected class represents
2. 📋 Symptoms: What are the characteristic signs to observe
3. 💊 Recommended Treatment: Organic and chemical solutions if necessary
4. 🛡️ Prevention: How to avoid this problem in the future
5. ⚠️ Precautions: Important points to monitor

Be concise but comprehensive. Use emojis to make reading enjoyable. Write in English.
''';
    } else {
      // Arabic (default)
      return '''
أنت خبير في الزراعة وصحة النباتات.

لقد قمت بفحص نبات ونظام الكشف الخاص بي حدد: "$detectedClass"
مستوى الثقة في الكشف: ${(confidence * 100).toStringAsFixed(1)}%

الحالة المكتشفة: $conditionLabel

$contextBlock$conditionGuidance

قدم لي نصائح مفصلة وعملية حول:
1. 🔍 التعريف: أكد ما تمثله هذه الفئة المكتشفة
2. 📋 الأعراض: ما هي العلامات المميزة التي يجب ملاحظتها
3. 💊 العلاج الموصى به: الحلول العضوية والكيميائية إذا لزم الأمر
4. 🛡️ الوقاية: كيفية تجنب هذه المشكلة في المستقبل
5. ⚠️ الاحتياطات: النقاط المهمة التي يجب مراقبتها

كن موجزاً ولكن شاملاً. استخدم الرموز التعبيرية لجعل القراءة ممتعة. اكتب بالعربية.
''';
    }
  }

  /// Fournit des conseils de secours en cas d'échec de l'IA
  String _getFallbackAdvice(
    String detectedClass,
    Map<String, dynamic>? analysisData,
    _TreeCondition condition,
  ) {
    final lang = language ?? 'ar';
    final contextSection = _buildContextSection(lang, analysisData);
    final conditionLabel = _conditionLabel(condition, lang);
    final adviceBody = _fallbackAdviceBody(condition, lang);
    final contextBlock = contextSection.isEmpty ? '' : '$contextSection\n\n';

    switch (lang) {
      case 'fr':
        return '''
🔍 Classe détectée : $detectedClass
🌡️ Condition : $conditionLabel

$contextBlock$adviceBody
''';
      case 'en':
        return '''
🔍 Detected class: $detectedClass
🌡️ Condition: $conditionLabel

$contextBlock$adviceBody
''';
      default:
        return '''
🔍 الفئة المكتشفة: $detectedClass
🌡️ الحالة: $conditionLabel

$contextBlock$adviceBody
''';
    }
  }

  String _buildContextSection(
    String languageCode,
    Map<String, dynamic>? analysisData,
  ) {
    if (analysisData == null || analysisData.isEmpty) return '';

    final treeType = analysisData['treeType'];
    final healthStatus = analysisData['healthStatus'];
    final issues = (analysisData['issues'] as List?)?.cast<Map<String, dynamic>>();
    final recommendations =
        (analysisData['recommendations'] as List?)?.cast<String>();

    String? translatedStatus() {
      if (healthStatus == null) return null;
      final status = healthStatus.toString();
      switch (languageCode) {
        case 'fr':
          switch (status) {
            case 'excellent':
              return 'excellent';
            case 'good':
              return 'bon';
            case 'fair':
              return 'moyen';
            case 'poor':
              return 'faible';
          }
          return status;
        case 'ar':
          switch (status) {
            case 'excellent':
              return 'ممتاز';
            case 'good':
              return 'جيد';
            case 'fair':
              return 'متوسط';
            case 'poor':
              return 'ضعيف';
          }
          return status;
        default:
          return status;
      }
    }

    final issuesBuffer = StringBuffer();
    if (issues != null && issues.isNotEmpty) {
      for (final issue in issues) {
        final type = issue['type'] ?? '';
        final severity = issue['severity'] ?? '';
        final description = issue['description'] ?? '';
        issuesBuffer.writeln('- $type ($severity): $description');
      }
    }

    final recsBuffer = StringBuffer();
    if (recommendations != null && recommendations.isNotEmpty) {
      for (final rec in recommendations) {
        recsBuffer.writeln('- $rec');
      }
    }

    switch (languageCode) {
      case 'fr':
        final buffer = StringBuffer("Informations d'analyse :\n");
        if (treeType != null) {
          buffer.writeln('- Type détecté : $treeType');
        }
        final statusLabel = translatedStatus();
        if (statusLabel != null) {
          buffer.writeln('- État de santé : $statusLabel');
        }
        if (issuesBuffer.isNotEmpty) {
          buffer
            ..writeln('- Problèmes identifiés :')
            ..write(issuesBuffer.toString().trimRight());
        }
        if (recsBuffer.isNotEmpty) {
          buffer
            ..writeln('- Recommandations existantes :')
            ..write(recsBuffer.toString().trimRight());
        }
        return buffer.toString().trim();
      case 'en':
        final buffer = StringBuffer('Analysis details:\n');
        if (treeType != null) {
          buffer.writeln('- Detected type: $treeType');
        }
        final statusLabel = translatedStatus();
        if (statusLabel != null) {
          buffer.writeln('- Health status: $statusLabel');
        }
        if (issuesBuffer.isNotEmpty) {
          buffer
            ..writeln('- Issues noticed:')
            ..write(issuesBuffer.toString().trimRight());
        }
        if (recsBuffer.isNotEmpty) {
          buffer
            ..writeln('- Existing recommendations:')
            ..write(recsBuffer.toString().trimRight());
        }
        return buffer.toString().trim();
      default:
        final buffer = StringBuffer('تفاصيل التحليل:\n');
        if (treeType != null) {
          buffer.writeln('- النوع المكتشف: $treeType');
        }
        final statusLabel = translatedStatus();
        if (statusLabel != null) {
          buffer.writeln('- حالة الصحة: $statusLabel');
        }
        if (issuesBuffer.isNotEmpty) {
          buffer
            ..writeln('- المشاكل المحددة:')
            ..write(issuesBuffer.toString().trimRight());
        }
        if (recsBuffer.isNotEmpty) {
          buffer
            ..writeln('- التوصيات الحالية:')
            ..write(recsBuffer.toString().trimRight());
        }
        return buffer.toString().trim();
    }
  }

  /// Génère des conseils en streaming (token par token)
  Stream<String> getAdviceStream({
    required String detectedClass,
    required double confidence,
  }) async* {
    final condition = _detectCondition(detectedClass, null);
    final prompt = _buildPrompt(
      detectedClass,
      confidence,
      null,
      condition,
    );

    try {
      await for (final token in _aiService.sendMessageStream(prompt)) {
        yield token;
      }
    } catch (e) {
      yield _getFallbackAdvice(
        detectedClass,
        null,
        condition,
      );
    }
  }

  _TreeCondition _detectCondition(
    String detectedClass,
    Map<String, dynamic>? analysisData,
  ) {
    final label = (analysisData?['treeType'] as String?) ?? detectedClass;
    final status = (analysisData?['healthStatus'] as String?) ?? '';

    final normalized = label.toLowerCase().replaceAll('’', "'");
    if (normalized.contains("besoin d'eau") ||
        normalized.contains('needs water') ||
        normalized.contains('lack of water')) {
      return _TreeCondition.needsWater;
    }
    if (normalized.contains('besoin de soleil') ||
        normalized.contains('needs sun') ||
        normalized.contains('lack of sun')) {
      return _TreeCondition.needsSun;
    }
    if (normalized.contains('bon etat') ||
        normalized.contains('good state') ||
        normalized.contains('healthy')) {
      return _TreeCondition.healthy;
    }

    switch (status.toLowerCase()) {
      case 'poor':
      case 'fair':
        return _TreeCondition.needsWater;
      default:
        return _TreeCondition.healthy;
    }
  }

  String _conditionLabel(_TreeCondition condition, String lang) {
    switch (lang) {
      case 'fr':
        switch (condition) {
          case _TreeCondition.needsWater:
            return "Manque d'eau";
          case _TreeCondition.needsSun:
            return 'Manque de soleil';
          case _TreeCondition.healthy:
            return 'Bon état';
        }
      case 'en':
        switch (condition) {
          case _TreeCondition.needsWater:
            return 'Needs water';
          case _TreeCondition.needsSun:
            return 'Needs more sunlight';
          case _TreeCondition.healthy:
            return 'Healthy';
        }
      default:
        switch (condition) {
          case _TreeCondition.needsWater:
            return 'يحتاج إلى الماء';
          case _TreeCondition.needsSun:
            return 'يحتاج إلى مزيد من الشمس';
          case _TreeCondition.healthy:
            return 'حالة جيدة';
        }
    }
  }

  String _conditionPromptGuidance(_TreeCondition condition, String lang) {
    switch (lang) {
      case 'fr':
        switch (condition) {
          case _TreeCondition.needsWater:
            return "L'arbre montre des signes de stress hydrique. Indique les symptômes typiques du manque d'eau, les actions correctives à court terme et une stratégie d'arrosage durable.";
          case _TreeCondition.needsSun:
            return "L'arbre manque de lumière. Détaille comment augmenter l'exposition au soleil en toute sécurité, les ajustements de taille ou de déplacement, et les précautions à prendre.";
          case _TreeCondition.healthy:
            return "L'arbre est globalement sain. Donne des recommandations d'entretien pour maintenir cette santé et anticiper les risques saisonniers.";
        }
      case 'en':
        switch (condition) {
          case _TreeCondition.needsWater:
            return 'The tree shows water stress. Explain typical symptoms, immediate watering steps, soil moisture management, and long-term irrigation habits.';
          case _TreeCondition.needsSun:
            return 'The tree lacks sunlight. Provide ways to increase sun exposure, pruning or relocation tips, and safety precautions.';
          case _TreeCondition.healthy:
            return 'The tree is healthy. Share maintenance tips to sustain vigor, seasonal monitoring, and preventive care.';
        }
      default:
        switch (condition) {
          case _TreeCondition.needsWater:
            return 'الشجرة تعاني من نقص الماء. اشرح الأعراض المتوقعة، خطوات الري العاجلة، كيفية إدارة رطوبة التربة وخطة الري المستقبلية.';
          case _TreeCondition.needsSun:
            return 'الشجرة تعاني من نقص ضوء الشمس. قدم طرقاً لزيادة التعرض للشمس، نصائح للتقليم أو نقل الشجرة، والاحتياطات اللازمة.';
          case _TreeCondition.healthy:
            return 'الشجرة بصحة جيدة. قدم نصائح صيانة للحفاظ على حيويتها، وما يجب مراقبته موسميًا، وإجراءات وقائية.';
        }
    }
  }

  String _fallbackAdviceBody(_TreeCondition condition, String lang) {
    switch (lang) {
      case 'fr':
        switch (condition) {
          case _TreeCondition.needsWater:
            return '''
💧 Hydratation urgente :
• Vérifiez l'humidité du sol à 5-10 cm de profondeur
• Arrosez lentement tôt le matin ou en fin de journée
• Ajoutez un paillage organique pour conserver l'eau

🛠️ Suivi :
• Contrôlez l'amélioration du feuillage dans les 48 h
• Évitez l'excès d'eau stagnante au pied

🛡️ Prévention :
• Planifiez 2 à 3 arrosages modérés par semaine
• Favorisez un système goutte-à-goutte si possible
''';
          case _TreeCondition.needsSun:
            return '''
☀️ Exposition lumineuse :
• Éclaircissez les branches qui créent de l'ombre
• Orientez progressivement la plante vers le soleil
• Assurez au moins 6 heures de lumière directe par jour

🛠️ Ajustements :
• Déplacez les obstacles proches qui bloquent la lumière
• Surveillez l'amélioration de la coloration des feuilles

🛡️ Prévention :
• Maintenez une ramure aérée
• Évitez le surpeuplement avec d'autres plants
''';
          case _TreeCondition.healthy:
            return '''
✅ Entretien courant :
• Continuez un arrosage équilibré (sol légèrement humide)
• Inspectez régulièrement feuilles et grappes
• Appliquez un apport nutritif adapté en début de saison

🛡️ Prévention :
• Gardez un paillage propre autour du tronc
• Désinfectez les outils de taille
• Anticipez les variations climatiques extrêmes
''';
        }
      case 'en':
        switch (condition) {
          case _TreeCondition.needsWater:
            return '''
💧 Rehydration steps:
• Check soil moisture 5–10 cm deep
• Water slowly in the morning or evening
• Add mulch to keep moisture in place

🛠️ Follow-up:
• Watch for foliage recovery within 48 hours
• Prevent standing water near the trunk

🛡️ Prevention:
• Plan 2–3 moderate waterings per week
• Use drip irrigation when possible
''';
          case _TreeCondition.needsSun:
            return '''
☀️ Sun exposure tips:
• Prune or tie back shading branches
• Gradually rotate the plant toward direct light
• Secure at least 6 hours of sunlight daily

🛠️ Adjustments:
• Relocate obstacles blocking light
• Monitor leaf color improvement

🛡️ Prevention:
• Keep the canopy airy
• Avoid crowding with nearby plants
''';
          case _TreeCondition.healthy:
            return '''
✅ Routine care:
• Maintain balanced watering (slightly moist soil)
• Inspect leaves and clusters every few days
• Provide balanced nutrition early in the season

🛡️ Prevention:
• Keep mulch clean around the trunk
• Sanitize pruning tools
• Prepare for sudden weather shifts
''';
        }
      default:
        switch (condition) {
          case _TreeCondition.needsWater:
            return '''
💧 إجراءات الري العاجلة:
• افحص رطوبة التربة على عمق 5-10 سم
• اسقِ ببطء في الصباح الباكر أو المساء
• أضف نشارة عضوية للحفاظ على الرطوبة

🛠️ المتابعة:
• راقب تحسن الأوراق خلال 48 ساعة
• تجنب تجمع الماء حول الجذور

🛡️ الوقاية:
• خطط لري معتدل 2-3 مرات أسبوعيًا
• استخدم الري بالتنقيط إن أمكن
''';
          case _TreeCondition.needsSun:
            return '''
☀️ تحسين التعرض للشمس:
• قم بتقليم الأغصان التي تحجب الضوء
• وجّه النبات تدريجيًا نحو الشمس المباشرة
• وفر ما لا يقل عن 6 ساعات من الضوء يوميًا

🛠️ التعديلات:
• أزل العوائق القريبة التي تمنع الضوء
• راقب تحسن لون الأوراق

🛡️ الوقاية:
• حافظ على تهوية جيدة للتاج
• تجنب تزاحم النباتات المجاورة
''';
          case _TreeCondition.healthy:
            return '''
✅ صيانة منتظمة:
• حافظ على ري متوازن (تربة رطبة قليلًا)
• افحص الأوراق والعناقيد بشكل دوري
• قدم تغذية متوازنة في بداية الموسم

🛡️ الوقاية:
• حافظ على نظافة النشارة حول الجذع
• عقّم أدوات التقليم
• استعد للتغيرات المناخية المفاجئة
''';
        }
    }
  }
}
