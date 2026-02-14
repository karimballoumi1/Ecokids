import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TMResult {
  final String label;
  final double confidence;
  TMResult(this.label, this.confidence);
}

class TMClassifier {
  Interpreter? _interpreter;
  List<String> _labels = const [];
  late final List<int> _inputShape;
  late final List<int> _outputShape;

  TMClassifier();

  Future<void> load() async {
    if (_interpreter != null) return;
    // Les chemins doivent correspondre exactement aux assets déclarés dans pubspec.yaml
    _interpreter = await Interpreter.fromAsset('lib/im/model.tflite');
    final labelsTxt = await rootBundle.loadString('lib/im/labels.txt');
    _labels = labelsTxt
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    _inputShape = _interpreter!.getInputTensor(0).shape;
    _outputShape = _interpreter!.getOutputTensor(0).shape;
  }

  Future<TMResult> classifyImageFromFile(String filePath) async {
    await load();
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw Exception('Impossible de lire l\'image');
    }

    final h = _inputShape.length >= 3 ? _inputShape[_inputShape.length - 3] : 224;
    final w = _inputShape.length >= 3 ? _inputShape[_inputShape.length - 2] : 224;

    final resized = img.copyResize(decoded, width: w, height: h);

    final inputTypeName = _interpreter!.getInputTensor(0).type.toString();
    final isFloat = inputTypeName.contains('float32') || inputTypeName.contains('float');

    // Préparer l'entrée selon le type du modèle
    Object input;
    if (isFloat) {
      // Modèle float32: utiliser Float32List normalisé
      final buffer = Float32List(1 * h * w * 3);
      int idx = 0;
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final p = resized.getPixel(x, y);
          buffer[idx++] = p.r / 255.0;
          buffer[idx++] = p.g / 255.0;
          buffer[idx++] = p.b / 255.0;
        }
      }
      input = buffer.reshape([1, h, w, 3]);
    } else {
      // Modèle uint8: utiliser Uint8List
      final buffer = Uint8List(1 * h * w * 3);
      int idx = 0;
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final p = resized.getPixel(x, y);
          buffer[idx++] = p.r.toInt();
          buffer[idx++] = p.g.toInt();
          buffer[idx++] = p.b.toInt();
        }
      }
      input = buffer.reshape([1, h, w, 3]);
    }

    // Sortie
    final numClasses = _outputShape.last;
    final outputTypeName = _interpreter!.getOutputTensor(0).type.toString();
    final outputIsFloat = outputTypeName.contains('float32') || outputTypeName.contains('float');
    
    Object output;
    if (outputIsFloat) {
      output = Float32List(1 * numClasses).reshape([1, numClasses]);
    } else {
      output = Uint8List(1 * numClasses).reshape([1, numClasses]);
    }

    _interpreter!.run(input, output);

    var bestIdx = 0;
    var bestScore = -1.0;
    
    // Extraire les scores selon le type de sortie
    if (output is List) {
      for (var i = 0; i < numClasses; i++) {
        final score = (output[0][i] as num).toDouble();
        if (score > bestScore) {
          bestScore = score;
          bestIdx = i;
        }
      }
    } else if (outputIsFloat && output is Float32List) {
      for (var i = 0; i < numClasses; i++) {
        final score = output[i].toDouble();
        if (score > bestScore) {
          bestScore = score;
          bestIdx = i;
        }
      }
    } else if (output is Uint8List) {
      for (var i = 0; i < numClasses; i++) {
        final score = output[i] / 255.0;
        if (score > bestScore) {
          bestScore = score;
          bestIdx = i;
        }
      }
    }

    final label = bestIdx < _labels.length ? _labels[bestIdx] : 'inconnu';
    return TMResult(label, bestScore);
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
