import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sign_language_scanner/core/constants.dart';
import '../../data/models/sidn_model.dart';

class HistoryItemCard extends StatelessWidget {
  final SignModel historyItem;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const HistoryItemCard({
    super.key,
    required this.historyItem,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Menggunakan Material + InkWell untuk efek sentuhan (ripple)
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
      ),
      clipBehavior: Clip.antiAlias, // Penting agar ripple tidak keluar border
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Row: Thumbnail + Main Texts + Delete Action
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thumbnail (Image or Fallback Text)
                  _buildThumbnail(context),

                  const SizedBox(width: AppConstants.spacingM),

                  // Content Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                historyItem.translatedText,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // Date Text
                            Text(
                              _formatSimpleDate(historyItem.timestamp),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppConstants.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Terdeteksi: "${historyItem.signText}"',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppConstants.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Delete Button (Small & Subtle)
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.close_rounded),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(), // Hapus default padding
                    iconSize: 20,
                    color: AppConstants.textSecondary,
                    tooltip: 'Hapus',
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spacingM),

              // 2. Confidence Bar
              Row(
                children: [
                  Text(
                    'Akurasi',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingS),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: historyItem.confidence,
                        backgroundColor: AppConstants.backgroundColor,
                        color: _getConfidenceColor(historyItem.confidence),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingS),
                  Text(
                    '${(historyItem.confidence * 100).toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _getConfidenceColor(historyItem.confidence),
                    ),
                  ),
                ],
              ),

              // 3. Suggestions (Optional - Only show if exists)
              if (historyItem.suggestions.isNotEmpty) ...[
                const SizedBox(height: AppConstants.spacingS),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: historyItem.suggestions.take(3).map((suggestion) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppConstants.surfaceColor,
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            suggestion,
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    final hasImage = historyItem.imagePath != null && File(historyItem.imagePath!).existsSync();

    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppConstants.backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusM),
        border: Border.all(color: Colors.grey.shade200),
        image: hasImage
            ? DecorationImage(
          image: FileImage(File(historyItem.imagePath!)),
          fit: BoxFit.cover,
        )
            : null,
      ),
      child: !hasImage
          ? Center(
        // Gunakan FittedBox agar teks panjang tidak overflow
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Text(
              historyItem.signText.isNotEmpty
                  ? historyItem.signText[0].toUpperCase()
                  : '?',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppConstants.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      )
          : null,
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return AppConstants.successColor;
    if (confidence >= 0.5) return AppConstants.warningColor; // Pastikan warningColor ada di constants
    return AppConstants.errorColor;
  }

  String _formatSimpleDate(DateTime date) {
    // Logic formatting sederhana untuk menghemat import intl di snippet ini
    // Sebaiknya gunakan DateFormat dari package:intl
    return "${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }
}