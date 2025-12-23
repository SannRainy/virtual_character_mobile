class SignEntity {
  final String id;
  final String detectedSign;
  final String translation;
  final double confidence;
  final DateTime timestamp;

  SignEntity({
    required this.id,
    required this.detectedSign,
    required this.translation,
    required this.confidence,
    required this.timestamp,
  });
}