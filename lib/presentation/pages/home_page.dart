import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_language_scanner/core/constants.dart';
import 'package:sign_language_scanner/presentation/widgets/feature_card.dart';
import 'package:sign_language_scanner/presentation/widgets/recent_translation_card.dart';

import '../controllers/app_controller.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: AppConstants.spacingXL),
              _buildWelcomeSection(context),
              const SizedBox(height: AppConstants.spacingXL),
              _buildQuickActions(context),
              const SizedBox(height: AppConstants.spacingXL),
              _buildRecentTranslations(context, ref),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/scan'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusXL),
        ),
        icon: const Icon(Icons.camera_alt_rounded, size: 24),
        label: const Text(
          'Mulai Scan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selamat Datang! 👋',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppConstants.spacingXS),
            Text(
              'SignAI Translator',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                foreground: Paint()
                  ..shader = AppConstants.primaryGradient.createShader(
                    const Rect.fromLTWH(0, 0, 200, 70),
                  ),
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/settings'),
          icon: Container(
            padding: const EdgeInsets.all(AppConstants.spacingS),
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusM),
              boxShadow: AppConstants.cardShadow,
            ),
            child: const Icon(Icons.settings_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        gradient: AppConstants.primaryGradient,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        boxShadow: AppConstants.elevatedShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Terjemahkan Bahasa Isyarat',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            'Arahkan kamera ke tangan untuk menerjemahkan bahasa isyarat menjadi teks dan suara',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingS,
                  vertical: AppConstants.spacingXS,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusS),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: Colors.white, size: 16),
                    const SizedBox(width: AppConstants.spacingXS),
                    Text(
                      'AI Powered',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spacingM),
              Text(
                'Akurasi 95%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fitur Utama',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: AppConstants.spacingM,
          mainAxisSpacing: AppConstants.spacingM,
          childAspectRatio: 1.1,
          children: [
            FeatureCard(
              icon: Icons.camera_alt_rounded,
              title: 'Scan Real-time',
              subtitle: 'Kamera langsung',
              color: AppConstants.primaryColor,
              onTap: () => Navigator.pushNamed(context, '/scan'),
            ),
            FeatureCard(
              icon: Icons.history_rounded,
              title: 'Riwayat',
              subtitle: 'Translasi sebelumnya',
              color: AppConstants.secondaryColor,
              onTap: () => Navigator.pushNamed(context, '/history'),
            ),
            FeatureCard(
              icon: Icons.volume_up_rounded,
              title: 'Text-to-Speech',
              subtitle: 'Konversi ke suara',
              color: const Color(0xFF8B5CF6),
              onTap: () {},
            ),
            FeatureCard(
              icon: Icons.school_rounded,
              title: 'Tutorial',
              subtitle: 'Belajar SIBI',
              color: const Color(0xFFF59E0B),
              onTap: () => Navigator.pushNamed(context, '/tutorial'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentTranslations(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final recentItems = history.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Translasi Terbaru',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (history.isNotEmpty)
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/history'),
                child: const Text('Lihat Semua'),
              ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingM),
        if (history.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacingL),
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusM),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.history_toggle_off_rounded,
                  size: 48,
                  color: AppConstants.textSecondary.withOpacity(0.5),
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  'Belum ada riwayat translasi',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppConstants.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentItems.length,
            separatorBuilder: (context, index) =>
            const SizedBox(height: AppConstants.spacingM),
            itemBuilder: (context, index) {
              final item = recentItems[index];
              return RecentTranslationCard(
                signText: item.signText,
                translatedText: item.translatedText,
                confidence: item.confidence,
                timestamp: item.timestamp,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/result',
                    arguments: {
                      'imagePath': item.imagePath,
                      'detectedText': item.signText,
                      'translatedText': item.translatedText,
                      'confidence': item.confidence,
                      'suggestions': item.suggestions,
                    },
                  );
                },
              );
            },
          ),
        const SizedBox(height: 80),
      ],
    );
  }
}