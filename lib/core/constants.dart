import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'SignAI Translator';
  static const String appVersion = '1.0.0';

  // Colors
  static const Color primaryColor = Color(0xFF4F46E5);    // Indigo-600
  static const Color secondaryColor = Color(0xFF10B981);  // Emerald-500
  static const Color accentColor = Color(0xFFF59E0B);     // Amber-500
  static const Color warningColor = Color(0xFFF59E0B);    // Perbaikan: Amber-500 (Disamakan dengan accent atau pilih Orange)
  static const Color errorColor = Color(0xFFEF4444);      // Red-500
  static const Color successColor = Color(0xFF10B981);    // Emerald-500

  static const Color backgroundColor = Color(0xFFF8FAFC); // Slate-50
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1E293B);     // Slate-800
  static const Color textSecondary = Color(0xFF64748B);   // Slate-500

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Border Radius
  static const double borderRadiusS = 8.0;
  static const double borderRadiusM = 12.0;
  static const double borderRadiusL = 16.0;
  static const double borderRadiusXL = 24.0;

  // Shadows
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 10,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];

  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  // ML Model Paths
  static const String mlModelPath = 'assets/ml_models/sign_language_model.tflite';
  static const String labelsPath = 'assets/ml_models/labels.txt';

  // Storage Keys
  static const String prefFirstLaunch = 'first_launch';
  static const String prefDarkMode = 'dark_mode';
  static const String prefLanguage = 'language';
  static const String prefHistory = 'translation_history';
}