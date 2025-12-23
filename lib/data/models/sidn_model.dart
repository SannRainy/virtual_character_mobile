class SignModel {
  final String id;
  final String signText;
  final String translatedText;
  final String? imagePath;
  final String? videoPath;
  final DateTime timestamp;
  final double confidence;
  final List<String> suggestions;

  SignModel({
    required this.id,
    required this.signText,
    required this.translatedText,
    this.imagePath,
    this.videoPath,
    required this.timestamp,
    required this.confidence,
    this.suggestions = const [],
  });

  factory SignModel.fromJson(Map<String, dynamic> json) {
    return SignModel(
      id: json['id'] ?? '',
      signText: json['signText'] ?? '',
      translatedText: json['translatedText'] ?? '',
      imagePath: json['imagePath'],
      videoPath: json['videoPath'],
      timestamp: DateTime.parse(json['timestamp']),
      confidence: (json['confidence'] ?? 0).toDouble(),
      suggestions: List<String>.from(json['suggestions'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'signText': signText,
      'translatedText': translatedText,
      'imagePath': imagePath,
      'videoPath': videoPath,
      'timestamp': timestamp.toIso8601String(),
      'confidence': confidence,
      'suggestions': suggestions,
    };
  }

  SignModel copyWith({
    String? id,
    String? signText,
    String? translatedText,
    String? imagePath,
    String? videoPath,
    DateTime? timestamp,
    double? confidence,
    List<String>? suggestions,
  }) {
    return SignModel(
      id: id ?? this.id,
      signText: signText ?? this.signText,
      translatedText: translatedText ?? this.translatedText,
      imagePath: imagePath ?? this.imagePath,
      videoPath: videoPath ?? this.videoPath,
      timestamp: timestamp ?? this.timestamp,
      confidence: confidence ?? this.confidence,
      suggestions: suggestions ?? this.suggestions,
    );
  }
}