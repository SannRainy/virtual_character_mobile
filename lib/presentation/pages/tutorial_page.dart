import 'package:flutter/material.dart';
import 'package:sign_language_scanner/core/constants.dart';

class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  int _selectedCategory = 0;

  // Data Dummy (Idealnya dari repository/JSON)
  final List<TutorialCategory> _categories = [
    TutorialCategory(
      id: 0,
      title: 'Alfabet SIBI',
      icon: Icons.abc_rounded,
      color: AppConstants.primaryColor,
      items: [
        TutorialItem(
          title: 'Huruf A',
          description: 'Tangan dikepal, jari telunjuk menghadap ke atas',
          imageUrl: 'assets/images/tutorial/A.gif',
          difficulty: 'Mudah',
        ),
        TutorialItem(
          title: 'Huruf B',
          description: 'Semua jari direntangkan, ibu jari ditekuk ke telapak',
          imageUrl: 'assets/images/tutorial/B.gif',
          difficulty: 'Mudah',
        ),
        TutorialItem(
          title: 'Huruf C',
          description: 'Jari membentuk seperti huruf C',
          imageUrl: 'assets/images/tutorial/C.gif',
          difficulty: 'Sedang',
        ),
      ],
    ),
    TutorialCategory(
      id: 1,
      title: 'Kata Umum',
      icon: Icons.chat_rounded,
      color: AppConstants.secondaryColor,
      items: [
        TutorialItem(
          title: 'Terima Kasih',
          description: 'Tangan di dada, gerakan ke depan',
          imageUrl: 'assets/images/tutorial/thank_you.gif',
          difficulty: 'Mudah',
        ),
        TutorialItem(
          title: 'Selamat Pagi',
          description: 'Gabungan gerakan "selamat" dan "pagi"',
          imageUrl: 'assets/images/tutorial/good_morning.gif',
          difficulty: 'Sedang',
        ),
      ],
    ),
    TutorialCategory(
      id: 2,
      title: 'Angka',
      icon: Icons.numbers_rounded,
      color: const Color(0xFF8B5CF6),
      items: [
        TutorialItem(
          title: 'Angka 1-5',
          description: 'Jari menunjukkan jumlah angka',
          imageUrl: 'assets/images/tutorial/numbers.gif',
          difficulty: 'Mudah',
        ),
      ],
    ),
    TutorialCategory(
      id: 3,
      title: 'Percakapan',
      icon: Icons.group_rounded,
      color: const Color(0xFFF59E0B),
      items: [
        TutorialItem(
          title: 'Perkenalan Diri',
          description: 'Memperkenalkan nama dan salam',
          imageUrl: 'assets/images/tutorial/introduction.gif',
          difficulty: 'Tinggi',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedCategory = _categories[_selectedCategory];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutorial SIBI'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // 1. Category Tabs (Improved UX)
          SizedBox(
            height: 110, // Sedikit dipertinggi agar bayangan tidak terpotong
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingL,
                vertical: AppConstants.spacingM,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                return _buildCategoryTab(_categories[index], index);
              },
            ),
          ),

          // 2. Content Area
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppConstants.backgroundColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spacingL,
                  AppConstants.spacingL,
                  AppConstants.spacingL,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedCategory.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: selectedCategory.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${selectedCategory.items.length} Materi',
                            style: TextStyle(
                              color: selectedCategory.color,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingM),

                    // Tutorial List
                    Expanded(
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: AppConstants.spacingL),
                        itemCount: selectedCategory.items.length,
                        itemBuilder: (context, index) {
                          return _buildTutorialItem(selectedCategory.items[index]);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTab(TutorialCategory category, int index) {
    final isSelected = _selectedCategory == index;

    return Container(
      margin: const EdgeInsets.only(right: AppConstants.spacingM),
      child: Material(
        color: isSelected ? category.color : Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        elevation: isSelected ? 4 : 1,
        shadowColor: category.color.withOpacity(0.3),
        child: InkWell(
          onTap: () => setState(() => _selectedCategory = index),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
          child: Container(
            width: 85,
            padding: const EdgeInsets.all(AppConstants.spacingS),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
              border: Border.all(
                color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.1),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  category.icon,
                  color: isSelected ? Colors.white : category.color,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  category.title.split(' ').first, // Ambil kata pertama saja
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppConstants.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTutorialItem(TutorialItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        boxShadow: AppConstants.cardShadow,
      ),
      clipBehavior: Clip.antiAlias, // Agar gambar tidak keluar border radius
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Image/Video Preview (FIXED: Added Image Logic)
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 180,
                width: double.infinity,
                color: AppConstants.backgroundColor,
                child: Image.asset(
                  item.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback jika gambar tidak ditemukan
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image_rounded,
                            size: 48,
                            color: Colors.grey.withOpacity(0.3),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Gambar tidak tersedia',
                            style: TextStyle(color: Colors.grey.withOpacity(0.5)),
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Play Icon Overlay
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  size: 32,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          // 2. Content Details
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getDifficultyColor(item.difficulty),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.difficulty.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppConstants.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingL),

                // Practice Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showPracticeDialog(item),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Coba Praktek'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: AppConstants.primaryColor),
                      foregroundColor: AppConstants.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPracticeDialog(TutorialItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Praktek: ${item.title}', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.front_hand_rounded,
              size: 64,
              color: AppConstants.primaryColor,
            ),
            const SizedBox(height: 16),
            const Text(
              'Arahkan kamera ke tangan Anda dan tirukan gerakan di tutorial.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Nanti'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Kirim arguments jika perlu (misal mode latihan)
              Navigator.pushNamed(context, '/scan');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Mulai'),
          ),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'mudah': return AppConstants.successColor;
      case 'sedang': return AppConstants.warningColor; // Use warningColor from updated constants
      case 'tinggi': return AppConstants.errorColor;
      default: return Colors.grey;
    }
  }
}

// --- Data Models (Bisa dipisah ke file model sendiri) ---

class TutorialCategory {
  final int id;
  final String title;
  final IconData icon;
  final Color color;
  final List<TutorialItem> items;

  TutorialCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });
}

class TutorialItem {
  final String title;
  final String description;
  final String imageUrl;
  final String difficulty;

  TutorialItem({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.difficulty,
  });
}