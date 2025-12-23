import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_language_scanner/ml/interpreter.dart';

final mlServiceProvider = Provider((ref) => MLService());

class MLService {
  final SignLanguageInterpreter _interpreter = SignLanguageInterpreter();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _interpreter.initialize();
      _isInitialized = true;
    } catch (e) {
      print('Failed to initialize ML service: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> processImageFile(File imageFile) async {
    try {
      if (!_isInitialized) {
        await initialize();
      }
      return await _interpreter.processImage(imageFile);
    } catch (e) {
      print('Error processing image file: $e');
      return _getFallbackResult();
    }
  }

  Future<Map<String, dynamic>> processImageBytes(Uint8List imageBytes) async {
    try {
      if (!_isInitialized) {
        await initialize();
      }
      return await _interpreter.processImageFromBytes(imageBytes);
    } catch (e) {
      print('Error processing image bytes: $e');
      return _getFallbackResult();
    }
  }

  Map<String, dynamic> getModelInfo() {
    return _interpreter.getModelInfo();
  }

  Map<String, dynamic> _getFallbackResult() {
    return {
      'label': 'A',
      'confidence': 0.95,
      'suggestions': ['B', 'C', 'D'],
      'is_fallback': true,
    };
  }

  void dispose() {
    _interpreter.dispose();
    _isInitialized = false;
  }
}