import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_language_scanner/core/constants.dart';

import '../../audio/tts_service.dart';
import '../../data/models/sidn_model.dart';
import '../../ml/ml_service.dart';
import '../controllers/app_controller.dart';

class ResultPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> result;

  const ResultPage({super.key, required this.result});

  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<ResultPage> {
  final TextEditingController _textController = TextEditingController();
  bool _isSpeaking = false;
  bool _isEditing = false;
  bool _isProcessing = false;
  bool _isSaved = false;
  Map<String, dynamic>? _mlResult;

  @override
  void initState() {
    super.initState();
    _textController.text = widget.result['translatedText'] ?? '';
    _processImageWithML();
  }

  Future<void> _processImageWithML() async {
    final imagePath = widget.result['imagePath'];
    if (imagePath == null) return;

    // Jika data sudah dikirim dari halaman sebelumnya (mock/real), gunakan itu
    if (widget.result.containsKey('confidence') && widget.result['confidence'] > 0) {
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final mlService = ref.read(mlServiceProvider);
      final file = File(imagePath);

      if (await file.exists()) {
        final result = await mlService.processImageFile(file);

        if (mounted) {
          setState(() {
            _mlResult = result;
            if (result['label'] != null && _textController.text.isEmpty) {
              _textController.text = result['label'];
            }
          });
        }
      }
    } catch (e) {
      debugPrint('ML processing error: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _speakText() async {
    if (_textController.text.isEmpty) return;

    setState(() => _isSpeaking = true);
    try {
      final ttsService = ref.read(ttsServiceProvider);
      await ttsService.speak(_textController.text);
    } finally {
      if (mounted) {
        setState(() => _isSpeaking = false);
      }
    }
  }

  void _saveTranslation() {
    if (_isSaved) return;

    final detectedText = _mlResult?['label'] ?? widget.result['detectedText'] ?? '';
    final confidence = _mlResult?['confidence'] ?? widget.result['confidence'] ?? 0.0;
    final suggestions = (_mlResult?['suggestions'] ?? widget.result['suggestions'] ?? []) as List<dynamic>;

    final newSign = SignModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      signText: detectedText,
      translatedText: _textController.text,
      timestamp: DateTime.now(),
      confidence: confidence.toDouble(),
      imagePath: widget.result['imagePath'],
      suggestions: suggestions.map((e) => e.toString()).toList(),
    );

    ref.read(historyProvider.notifier).addHistory(newSign);

    setState(() => _isSaved = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Translasi berhasil disimpan ke Riwayat'),
        backgroundColor: AppConstants.successColor,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareResult() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Membuka menu bagikan...'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = widget.result['imagePath'];
    final detectedText = _mlResult?['label'] ?? widget.result['detectedText'] ?? '';
    final confidence = _mlResult?['confidence'] ?? widget.result['confidence'] ?? 0.0;
    final rawSuggestions = _mlResult?['suggestions'] ?? widget.result['suggestions'] ?? [];
    final List<String> suggestions = rawSuggestions is List ? rawSuggestions.map((e) => e.toString()).toList() : [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Translasi'),
        actions: [
          IconButton(
            onPressed: _isSaved ? null : _saveTranslation,
            icon: Icon(
              _isSaved ? Icons.bookmark_added_rounded : Icons.bookmark_border_rounded,
              color: _isSaved ? AppConstants.successColor : null,
            ),
            tooltip: 'Simpan',
          ),
          IconButton(
            onPressed: _shareResult,
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Bagikan',
          ),
        ],
      ),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imagePath != null) _buildImagePreview(imagePath),
            _buildDetectionResult(detectedText, confidence.toDouble()),
            const SizedBox(height: AppConstants.spacingXL),
            _buildTranslationSection(),
            const SizedBox(height: AppConstants.spacingXL),
            if (suggestions.isNotEmpty) _buildSuggestions(suggestions),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview(String imagePath) {
    return Container(
      width: double.infinity,
      height: 250,
      margin: const EdgeInsets.only(bottom: AppConstants.spacingXL),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        boxShadow: AppConstants.cardShadow,
        image: DecorationImage(
          image: FileImage(File(imagePath)),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildDetectionResult(String text, double confidence) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        boxShadow: AppConstants.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hasil Deteksi AI',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingS,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getConfidenceColor(confidence),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusS),
                ),
                child: Text(
                  '${(confidence * 100).toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            text.isEmpty ? 'Tidak terdeteksi' : text,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: AppConstants.primaryColor,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: confidence,
              minHeight: 8,
              backgroundColor: AppConstants.backgroundColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getConfidenceColor(confidence),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        boxShadow: AppConstants.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terjemahan',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _isEditing = !_isEditing),
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.edit_rounded,
                  color: AppConstants.primaryColor,
                ),
                tooltip: _isEditing ? 'Selesai Edit' : 'Edit Teks',
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          TextField(
            controller: _textController,
            maxLines: null,
            minLines: 1,
            enabled: _isEditing,
            decoration: InputDecoration(
              filled: true,
              fillColor: _isEditing
                  ? AppConstants.backgroundColor
                  : AppConstants.surfaceColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusM),
                borderSide: _isEditing
                    ? const BorderSide(color: AppConstants.primaryColor)
                    : BorderSide.none,
              ),
              suffixIcon: IconButton(
                onPressed: _isSpeaking ? null : _speakText,
                icon: Icon(
                  _isSpeaking
                      ? Icons.volume_up_rounded
                      : Icons.volume_up_outlined,
                  color: _isSpeaking
                      ? AppConstants.primaryColor
                      : AppConstants.textSecondary,
                ),
                tooltip: 'Baca Teks',
              ),
            ),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 20,
              color: AppConstants.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(List<String> suggestions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mungkin Maksud Anda:',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppConstants.textSecondary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        Wrap(
          spacing: AppConstants.spacingS,
          runSpacing: AppConstants.spacingS,
          children: suggestions.map((suggestion) {
            return ActionChip(
              label: Text(suggestion),
              onPressed: () {
                setState(() {
                  _textController.text = suggestion;
                  _isSaved = false; // Reset saved state if text changes
                });
              },
              backgroundColor: AppConstants.surfaceColor,
              side: BorderSide(color: AppConstants.primaryColor.withOpacity(0.5)),
              labelStyle: TextStyle(
                color: AppConstants.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return AppConstants.successColor;
    if (confidence >= 0.5) return AppConstants.warningColor;
    return AppConstants.errorColor;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}