import 'package:flutter/material.dart';
import 'package:sign_language_scanner/core/constants.dart';
import 'package:sign_language_scanner/core/utils.dart';

class RecentTranslationCard extends StatelessWidget {
  final String signText;
  final String translatedText;
  final double confidence;
  final DateTime timestamp;
  final VoidCallback onTap;

  const RecentTranslationCard({
    super.key,
    required this.signText,
    required this.translatedText,
    required this.confidence,
    required this.timestamp,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        decoration: BoxDecoration(
          color: AppConstants.surfaceColor,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
          boxShadow: AppConstants.cardShadow,
        ),
        child: Row(
          children: [
            // Sign Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusM),
              ),
              child: Center(
                child: Text(
                  signText.length > 3 ? signText.substring(0, 3) : signText,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppConstants.primaryColor,
                  ),
                ),
              ),
            ),

            const SizedBox(width: AppConstants.spacingM),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translatedText,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppConstants.spacingXS),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: AppConstants.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        AppUtils.formatDateTime(timestamp),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppConstants.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppUtils.getConfidenceColor(confidence),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          AppUtils.formatConfidence(confidence),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Arrow
            const Icon(
              Icons.chevron_right_rounded,
              color: AppConstants.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}