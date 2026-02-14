import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../services/tm_classifier.dart';
import '../../services/treatment_advisor.dart';
import '../../providers/language_provider.dart';
import '../../SQLite/tree_state_db.dart';
import '../../JsonModels/tree_state_model.dart';

class ScanTab extends StatefulWidget {
  const ScanTab({super.key});

  @override
  State<ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<ScanTab> {
  final ImagePicker _picker = ImagePicker();
  late final TMClassifier _tm;
  final TreeStateDatabase _db = TreeStateDatabase();
  final Uuid _uuid = const Uuid();
  Uint8List? _imageBytes;
  bool _sending = false;
  String _statusText = '';
  String _adviceText = '';
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _initTMClassifier();
  }

  void _initTMClassifier() {
    _tm = TMClassifier();
  }

  @override
  void dispose() {
    // TMClassifier doesn't have a dispose method
    _db.close();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    if (_sending) return;
    
    // Reset state
    setState(() {
      _imageBytes = null;
      _imagePath = null;
      _statusText = '';
      _adviceText = '';
    });

    // Analyse automatique
    await _pickAndAnalyzeImage(source);
  }

  Future<void> _pickAndAnalyzeImage(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 90,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    setState(() {
      _imageBytes = bytes;
      _imagePath = file.path;
      _statusText = '';
      _adviceText = '';
      _sending = true;
    });

    try {
      // Analyse locale de l'état de l'arbre (modèle TMClassifier)
      final tmResult = await _tm.classifyImageFromFile(file.path);

      final analysisData = {
        'treeType': tmResult.label,
        'healthScore': (tmResult.confidence * 100).clamp(0, 100),
        'healthStatus': tmResult.confidence >= 0.7
            ? 'good'
            : tmResult.confidence >= 0.4
                ? 'fair'
                : 'poor',
        'issues': <Map<String, dynamic>>[],
        'recommendations': <String>[],
      };

      final treeState = TreeState(
        id: _uuid.v4(),
        timestamp: DateTime.now(),
        treeType: tmResult.label,
        healthMetrics: analysisData,
        imagePath: file.path,
        healthScore: (analysisData['healthScore'] as num).toDouble(),
      );

      // Sauvegarde dans la base de données
      await _db.createTreeState(treeState);

      final adviceText = await _generateAiAdvice(
        label: tmResult.label,
        confidence: tmResult.confidence,
        analysisData: analysisData,
        languageProvider: languageProvider,
      );

      final updatedTreeState = treeState.copyWith(advice: adviceText);
      await _db.updateTreeState(updatedTreeState);

      if (!mounted) return;

      // Mise à jour de l'interface utilisateur
      setState(() {
        _statusText = _formatTreeStatus(updatedTreeState);
        _adviceText = adviceText;
        _sending = false;
      });

    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusText = '❌ ${languageProvider.translate('error_analyzing_tree')}: $e';
        _adviceText = '';
        _sending = false;
      });
    }
  }

  Future<void> _analyzeDisease() async {
    final path = _imagePath;
    if (path == null || _sending) return;

    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    setState(() {
      _sending = true;
      _statusText = languageProvider.translate('analyzing');
      _adviceText = '';
    });

    try {
      await _tm.load();
      final result = await _tm.classifyImageFromFile(path);
      if (!mounted) return;

      final confidenceText = result.confidence > 0.7
          ? languageProvider.translate('high_confidence')
          : result.confidence > 0.4
              ? languageProvider.translate('medium_confidence')
              : languageProvider.translate('low_confidence');

      setState(() {
        _statusText = '🌿 ${languageProvider.translate('disease_detection')}\n\n'
            '📊 ${languageProvider.translate('scan_result')}\n'
            '🏷️ ${languageProvider.translate('detected_class')}: ${result.label}\n'
            '📈 ${languageProvider.translate('confidence_level')}: ${(result.confidence * 100).toStringAsFixed(1)}%\n\n'
            '${result.confidence > 0.7 ? '✅' : result.confidence > 0.4 ? '⚠️' : '❌'} $confidenceText';
      });

      final adviceData = {
        'treeType': result.label,
        'healthScore': (result.confidence * 100).clamp(0, 100),
        'healthStatus': result.confidence >= 0.7
            ? 'good'
            : result.confidence >= 0.4
                ? 'fair'
                : 'poor',
        'issues': <Map<String, dynamic>>[
          {
            'type': 'disease_detection',
            'severity': result.confidence >= 0.7
                ? 'medium'
                : result.confidence >= 0.4
                    ? 'high'
                    : 'very_high',
            'description':
                '${languageProvider.translate('detected_class')}: ${result.label}',
          }
        ],
        'recommendations': <String>[],
      };

      final adviceText = await _generateAiAdvice(
        label: result.label,
        confidence: result.confidence,
        analysisData: adviceData,
        languageProvider: languageProvider,
      );

      setState(() {
        _adviceText = adviceText;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusText = '❌ ${languageProvider.translate('error')}: $e';
        _adviceText = '';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _analyzeTreeState() async {
    final path = _imagePath;
    if (path == null || _sending) return;

    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    setState(() {
      _sending = true;
      _statusText = '';
      _adviceText = '';
    });

    try {
      final tmResult = await _tm.classifyImageFromFile(path);
      final analysisData = {
        'treeType': tmResult.label,
        'healthScore': (tmResult.confidence * 100).clamp(0, 100),
        'healthStatus': tmResult.confidence >= 0.7
            ? 'good'
            : tmResult.confidence >= 0.4
                ? 'fair'
                : 'poor',
        'issues': <Map<String, dynamic>>[],
        'recommendations': <String>[],
      };

      final treeState = TreeState(
        id: _uuid.v4(),
        timestamp: DateTime.now(),
        treeType: tmResult.label,
        healthMetrics: analysisData,
        imagePath: path,
        healthScore: (analysisData['healthScore'] as num).toDouble(),
      );

      await _db.createTreeState(treeState);

      final adviceText = await _generateAiAdvice(
        label: tmResult.label,
        confidence: tmResult.confidence,
        analysisData: analysisData,
        languageProvider: languageProvider,
      );

      final updatedTreeState = treeState.copyWith(advice: adviceText);
      await _db.updateTreeState(updatedTreeState);

      if (!mounted) return;

      // Update UI
      setState(() {
        _statusText = _formatTreeStatus(updatedTreeState);
        _adviceText = adviceText;
      });
    } catch (e) {
      debugPrint('Error analyzing tree state: $e');
      if (!mounted) return;

      setState(() {
        _statusText = '❌ ${languageProvider.translate('error_analyzing_tree')}: $e';
        _adviceText = '';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error analyzing tree: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _formatTreeStatus(TreeState treeState) {
    final rawLabel = treeState.treeType;
    final cleaned = rawLabel.replaceAll('_', ' ').trim();
    return cleaned.isNotEmpty ? cleaned : rawLabel;
  }

  Future<String> _generateAiAdvice({
    required String label,
    required double confidence,
    required Map<String, dynamic> analysisData,
    required LanguageProvider languageProvider,
  }) async {
    final advisor = TreatmentAdvisor(
      language: languageProvider.currentLanguage,
    );

    try {
      final adviceModel = await advisor.getAdviceForDetection(
        detectedClass: label,
        confidence: confidence,
        analysisData: analysisData,
      );
      final trimmed = adviceModel.aiAdvice.trim();
      if (trimmed.isNotEmpty) {
        return trimmed;
      }
    } catch (e) {
      debugPrint('AI advice error: $e');
    }

    return '⚠️ ${languageProvider.translate('advice_error')}';
  }

  Future<void> _getAIAdvice(String detectedClass, double confidence) async {
    if (!mounted) return;
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    try {
      final advisor =
          TreatmentAdvisor(language: languageProvider.currentLanguage);
      final advice = await advisor.getAdviceForDetection(
        detectedClass: detectedClass,
        confidence: confidence,
      );

      if (!mounted) return;

      setState(() {
        _adviceText = advice.toString();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _adviceText = '⚠️ ${languageProvider.translate('advice_error')}: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isRtl = languageProvider.currentLanguage == 'ar';

    return Scaffold(
      body: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
        children: [
          // En-tête
          AppBar(
            title: Text(languageProvider.translate('tree_health_analysis')),
            elevation: 0,
            automaticallyImplyLeading: false,
          ),

          // Zone d'affichage de l'image et des résultats
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.grey[900] : Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.translate('scan_tab_description'),
                          textAlign: isRtl ? TextAlign.right : TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDarkMode ? Colors.white : Colors.green[900],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          languageProvider.translate('scan_tab_role'),
                          textAlign: isRtl ? TextAlign.right : TextAlign.left,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDarkMode ? Colors.grey[300] : Colors.green[800],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Aperçu de l'image
                  if (_imageBytes != null)
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          _imageBytes!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.nature,
                            size: 60,
                            color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            languageProvider.translate('select_image_to_analyze'),
                            style: TextStyle(
                              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  if (_statusText.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey[850] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _statusText,
                        textAlign: isRtl ? TextAlign.right : TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                    )
                  else if (_sending)
                    const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(),
                    ),
                  const SizedBox(height: 16),
                  if (_adviceText.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey[850] : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _adviceText,
                        textAlign: isRtl ? TextAlign.right : TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Boutons d'action
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Bouton Galerie
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _sending ? null : () => _pick(ImageSource.gallery),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDarkMode ? Colors.grey[800] : Colors.white,
                      foregroundColor: isDarkMode ? Colors.white : Colors.grey[800],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                        ),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.photo_library),
                    label: Text(languageProvider.translate('gallery')),
                  ),
                ),
                const SizedBox(width: 16),
                // Bouton Appareil photo
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _sending ? null : () => _pick(ImageSource.camera),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    label: Text(
                      languageProvider.translate('camera'),
                      style: const TextStyle(color: Colors.white),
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
