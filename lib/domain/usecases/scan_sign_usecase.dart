import 'package:sign_language_scanner/domain/entities/sign_entity.dart';

abstract class ScanSignUseCase {
  Future<SignEntity> scanFromImage(String imagePath);
  Future<SignEntity> scanFromCamera();
  Future<List<SignEntity>> scanMultiple(List<String> imagePaths);
}