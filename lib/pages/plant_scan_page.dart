import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/language_provider.dart';
import '../services/local_model_service.dart';
import '../services/tm_classifier.dart';

class PlantScanPage extends StatefulWidget {
  const PlantScanPage({super.key});

  @override
  State<PlantScanPage> createState() => _PlantScanPageState();
}

class _PlantScanPageState extends State<PlantScanPage> {
  final ImagePicker _picker = ImagePicker();
  late TMClassifier _classifier;

  Uint8List? _imageBytes;
  String? _imagePath;
  bool _sending = false;
  TMResult? _tmResult;
  bool _loadingAdvice = false;
  String _aiAdvice = '';
  String? _errorMessage;
  LocalModelService? _modelService;
  bool _ownsModelService = false;
  String? _currentLanguage;

  @override
  void initState() {
    super.initState();
    _classifier = TMClassifier();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.currentLanguage;
    if (_currentLanguage != lang) {
      _classifier.close();
      _classifier = TMClassifier();
      _currentLanguage = lang;
    }

    LocalModelService? inherited;
    try {
      inherited = Provider.of<LocalModelService>(context, listen: false);
    } on ProviderNotFoundException {
      inherited = null;
    }

    if (inherited != null) {
      if (_ownsModelService && _modelService != null) {
        _modelService!.dispose();
        _ownsModelService = false;
      }
      _modelService = inherited;
    } else if (_modelService == null) {
      _modelService = LocalModelService();
      _ownsModelService = true;
    }
  }

  @override
  void dispose() {
    _classifier.close();
    if (_ownsModelService) {
      _modelService?.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    if (_sending) return;

    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 90,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _imagePath = file.path;
      _tmResult = null;
      _aiAdvice = '';
      _errorMessage = null;
    });
  }

  Future<void> _analyze() async {
    if (_imagePath == null || _sending) return;

    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    setState(() {
      _sending = true;
      _tmResult = null;
      _aiAdvice = '';
      _errorMessage = null;
    });

    try {
      final result = await _classifier.classifyImageFromFile(_imagePath!);
      if (!mounted) return;

      setState(() {
        _tmResult = result;
      });

      await _fetchAiAdvice(result, languageProvider.currentLanguage);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
        });
      }
    }
  }

  Future<void> _fetchAiAdvice(TMResult result, String language) async {
    var service = _modelService;
    if (service == null) {
      service = LocalModelService();
      _modelService = service;
      _ownsModelService = true;
    }

    setState(() {
      _loadingAdvice = true;
      _aiAdvice = '';
    });

    final prompt = _buildAdvicePrompt(result.label, result.confidence, language);

    try {
      final response = await service.sendMessage(prompt);
      if (!mounted) return;
      setState(() {
        _aiAdvice = response;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _aiAdvice = '⚠️ ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingAdvice = false;
        });
      }
    }
  }

  String _buildAdvicePrompt(String label, double confidence, String language) {
    final percent = (confidence * 100).toStringAsFixed(1);
    switch (language) {
      case 'ar':
        return '''
أنت خبير في النباتات. لدي نتيجة فحص من نموذج Teachable Machine:
- الفئة المكتشفة: "$label"
- مستوى الثقة: $percent%

قدم شرحاً موجزاً:
1. التعريف بهذه الفئة
2. الاستخدامات أو الفوائد الرئيسية
3. أي معلومات تعليمية مناسبة للأطفال

اكتب الإجابة بالعربية وبأسلوب مبسط مع رموز تعبيرية مناسبة.
''';
      case 'en':
        return '''
You are an expert guide for kids. I have a scan result from a Teachable Machine model:
- Detected class: "$label"
- Confidence level: $percent%

Please provide:
1. A short explanation of what this class represents
2. Key uses or fun facts
3. Simple care or safety tips

Answer in English, friendly tone, and include a few emojis to keep it engaging.
''';
      default:
        return '''
Tu es un expert pour les enfants. Voici le résultat d'un scan Teachable Machine :
- Classe détectée : "$label"
- Niveau de confiance : $percent%

Donne :
1. Une brève description de cette classe
2. Ses utilisations ou faits intéressants
3. Des conseils simples de soin ou de sécurité

Réponds en français avec un ton éducatif et quelques emojis.
''';
    }
  }

  void _clearAll() {
    setState(() {
      _imageBytes = null;
      _imagePath = null;
      _tmResult = null;
      _aiAdvice = '';
      _errorMessage = null;
      _loadingAdvice = false;
    });
  }

  Widget _buildDetectionSection(
      LanguageProvider languageProvider, ThemeData theme) {
    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '${languageProvider.translate('error')}: $_errorMessage',
          style: TextStyle(color: theme.colorScheme.onErrorContainer),
        ),
      );
    }

    if (_tmResult == null) {
      return Text(
        languageProvider.translate('results_here'),
        style: theme.textTheme.bodyMedium,
      );
    }

    final confidence = (_tmResult!.confidence.clamp(0.0, 1.0)) as double;
    final confidencePercent = (confidence * 100).toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${languageProvider.translate('detected_class')}: ${_tmResult!.label}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '${languageProvider.translate('confidence_level')}: $confidencePercent%',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: confidence,
          minHeight: 6,
        ),
      ],
    );
  }

  Widget _buildAdviceSection(LanguageProvider languageProvider, ThemeData theme) {
    if (_loadingAdvice) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_aiAdvice.isEmpty) {
      return Text(
        languageProvider.translate('generating_advice'),
        style: theme.textTheme.bodyMedium,
      );
    }

    return SelectableText(
      _aiAdvice,
      style: theme.textTheme.bodyMedium,
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final translate = languageProvider.translate;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(translate('tree_health_analysis')),
        actions: [
          IconButton(
            onPressed: _sending ? null : _clearAll,
            icon: const Icon(Icons.delete_outline),
            tooltip: translate('clear'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _sending ? null : () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: Text(translate('camera')),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _sending ? null : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: Text(translate('gallery')),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed:
                      (_imageBytes == null || _sending) ? null : _analyze,
                  icon: _sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search),
                  label: Text(translate('scan')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      height: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _imageBytes == null
                          ? Center(child: Text(translate('no_image')))
                          : Image.memory(_imageBytes!, fit: BoxFit.contain),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              translate('scan_result'),
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            _buildDetectionSection(languageProvider, theme),
                            const SizedBox(height: 16),
                            Text(
                              translate('ai_advice'),
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            _buildAdviceSection(languageProvider, theme),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
