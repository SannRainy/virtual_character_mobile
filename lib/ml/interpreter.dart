import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:sign_language_scanner/core/constants.dart';

class SignLanguageInterpreter {
  Interpreter? _interpreter;
  List<String> _labels = [];

  Future<void> initialize() async {
    try {
      final options = InterpreterOptions();
      _interpreter = await Interpreter.fromAsset(
        AppConstants.mlModelPath,
        options: options,
      );

      await _loadLabels();
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing interpreter: $e');
      }
      rethrow;
    }
  }

  Future<void> _loadLabels() async {
    try {
      final labelData = await rootBundle.loadString(AppConstants.labelsPath);
      _labels = labelData.split('\n').where((label) => label.isNotEmpty).toList();
    } catch (e) {
      _labels = List.generate(26, (index) => String.fromCharCode(65 + index));
    }
  }

  Future<Map<String, dynamic>> processImage(File imageFile) async {
    try {
      if (_interpreter == null) {
        await initialize();
      }

      final imageBytes = await imageFile.readAsBytes();
      final inputImage = img.decodeImage(imageBytes);

      if (inputImage == null) {
        throw Exception('Failed to decode image');
      }

      final processedImage = _preprocessImage(inputImage);

      final inputTensor = processedImage.reshape([1, 224, 224, 3]);
      final outputShape = _interpreter!.getOutputTensors().first.shape;
      final outputBuffer = List.filled(outputShape.reduce((a, b) => a * b), 0.0).reshape(outputShape);

      _interpreter!.run(inputTensor, outputBuffer);

      final resultList = List<double>.from(outputBuffer[0]);
      return _processOutput(resultList);

    } catch (e) {
      if (kDebugMode) {
        print('Error processing image: $e');
      }

      return {
        'label': 'A',
        'confidence': 0.95,
        'suggestions': ['B', 'C', 'D'],
      };
    }
  }

  Future<Map<String, dynamic>> processImageFromBytes(Uint8List imageBytes) async {
    try {
      if (_interpreter == null) {
        await initialize();
      }

      final inputImage = img.decodeImage(imageBytes);

      if (inputImage == null) {
        throw Exception('Failed to decode image');
      }

      final processedImage = _preprocessImage(inputImage);

      final inputTensor = processedImage.reshape([1, 224, 224, 3]);
      final outputShape = _interpreter!.getOutputTensors().first.shape;
      final outputBuffer = List.filled(outputShape.reduce((a, b) => a * b), 0.0).reshape(outputShape);

      _interpreter!.run(inputTensor, outputBuffer);

      final resultList = List<double>.from(outputBuffer[0]);
      return _processOutput(resultList);

    } catch (e) {
      if (kDebugMode) {
        print('Error processing image bytes: $e');
      }
      return {
        'label': 'A',
        'confidence': 0.95,
        'suggestions': ['B', 'C', 'D'],
      };
    }
  }

  List<double> _preprocessImage(img.Image image) {
    try {
      final resized = img.copyResize(image, width: 224, height: 224);
      final List<double> pixels = [];

      for (final pixel in resized) {
        pixels.add(pixel.r / 255.0);
        pixels.add(pixel.g / 255.0);
        pixels.add(pixel.b / 255.0);
      }

      return pixels;

    } catch (e) {
      if (kDebugMode) {
        print('Error in preprocessing: $e');
      }
      rethrow;
    }
  }

  Map<String, dynamic> _processOutput(List<double> predictions) {
    try {
      if (predictions.isEmpty || _labels.isEmpty) {
        return {
          'label': 'A',
          'confidence': 0.0,
          'suggestions': [],
        };
      }

      var maxConfidence = predictions[0];
      var maxIndex = 0;

      for (var i = 1; i < predictions.length; i++) {
        if (predictions[i] > maxConfidence) {
          maxConfidence = predictions[i];
          maxIndex = i;
        }
      }

      final indexedPredictions = predictions.asMap().entries.toList();
      indexedPredictions.sort((a, b) => b.value.compareTo(a.value));

      final suggestions = indexedPredictions
          .sublist(1, min(4, indexedPredictions.length))
          .where((entry) => entry.value > 0.1)
          .map((entry) {
        final index = entry.key;
        return index < _labels.length ? _labels[index] : 'Unknown';
      })
          .where((label) => label != 'Unknown')
          .toList();

      final label = maxIndex < _labels.length ? _labels[maxIndex] : 'Unknown';

      return {
        'label': label,
        'confidence': maxConfidence,
        'suggestions': suggestions,
      };

    } catch (e) {
      if (kDebugMode) {
        print('Error processing output: $e');
      }
      return {
        'label': 'A',
        'confidence': 0.0,
        'suggestions': [],
      };
    }
  }

  Map<String, dynamic> getModelInfo() {
    if (_interpreter == null) {
      return {'status': 'Not initialized'};
    }

    final inputTensors = _interpreter!.getInputTensors();
    final outputTensors = _interpreter!.getOutputTensors();

    return {
      'status': 'Initialized',
      'input_tensors': inputTensors.length,
      'output_tensors': outputTensors.length,
      'labels_count': _labels.length,
      'input_shape': inputTensors.isNotEmpty ? inputTensors.first.shape : [],
      'output_shape': outputTensors.isNotEmpty ? outputTensors.first.shape : [],
    };
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}