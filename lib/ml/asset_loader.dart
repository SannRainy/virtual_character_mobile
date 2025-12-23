import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class AssetLoader {
  static Future<File> copyAssetToLocal(String assetPath) async {
    try {
      final byteData = await rootBundle.load(assetPath);
      final buffer = byteData.buffer;
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/${assetPath.split('/').last}');

      await file.writeAsBytes(
          buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes));

      return file;
    } catch (e) {
      throw Exception('Failed to copy asset: $e');
    }
  }

  static Future<String> loadAssetAsString(String assetPath) async {
    try {
      return await rootBundle.loadString(assetPath);
    } catch (e) {
      throw Exception('Failed to load asset: $e');
    }
  }

  static Future<ByteData> loadAssetAsBytes(String assetPath) async {
    try {
      return await rootBundle.load(assetPath);
    } catch (e) {
      throw Exception('Failed to load asset: $e');
    }
  }
}