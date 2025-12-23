import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:sign_language_scanner/core/constants.dart';
import 'package:sign_language_scanner/presentation/widgets/history_item_card.dart';

import '../../data/models/sidn_model.dart';
import '../controllers/app_controller.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  String _filter = 'all'; // 'all', 'today', 'week', 'month'
  String _searchQuery = '';

  List<SignModel> _getFilteredHistory(List<SignModel> allItems) {
    var filtered = allItems;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((item) {
        return item.translatedText.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            item.signText.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Apply time filter
    final now = DateTime.now();
    if (_filter == 'today') {
      filtered = filtered.where((item) {
        return item.timestamp.day == now.day &&
            item.timestamp.month == now.month &&
            item.timestamp.year == now.year;
      }).toList();
    } else if (_filter == 'week') {
      final weekAgo = now.subtract(const Duration(days: 7));
      filtered = filtered.where((item) => item.timestamp.isAfter(weekAgo)).toList();
    } else if (_filter == 'month') {
      final monthAgo = now.subtract(const Duration(days: 30));
      filtered = filtered.where((item) => item.timestamp.isAfter(monthAgo)).toList();
    }

    return filtered;
  }

  Map<String, List<SignModel>> _groupHistory(List<SignModel> items) {
    final grouped = <String, List<SignModel>>{};

    for (final item in items) {
      final dateKey = DateFormat('yyyy-MM-dd').format(item.timestamp);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(item);
    }

    return grouped;
  }

  void _clearAllHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Riwayat'),
        content: const Text('Apakah Anda yakin ingin menghapus semua riwayat translasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(historyProvider.notifier).clearHistory();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Riwayat telah dihapus')),
                );
              }
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppConstants.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  void _exportHistory() {
    // Implement export logic here using the provider data
    // final data = ref.read(historyProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur ekspor akan segera tersedia'),
        backgroundColor: AppConstants.primaryColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch global history state
    final allHistory = ref.watch(historyProvider);
    final filteredHistory = _getFilteredHistory(allHistory);
    final groupedHistory = _groupHistory(filteredHistory);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Translasi'),
        actions: [
          IconButton(
            onPressed: allHistory.isEmpty ? null : _exportHistory,
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Ekspor Riwayat',
          ),
          IconButton(
            onPressed: allHistory.isEmpty ? null : _clearAllHistory,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Hapus Semua',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Bar
          _buildFilterBar(),

          // Statistics
          _buildStatistics(filteredHistory),

          // History List
          Expanded(
            child: _buildHistoryList(filteredHistory, groupedHistory),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      child: Column(
        children: [
          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari riwayat...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                onPressed: () => setState(() => _searchQuery = ''),
                icon: const Icon(Icons.clear_rounded),
              )
                  : null,
              filled: true,
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          const SizedBox(height: AppConstants.spacingM),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Semua', 'all'),
                _buildFilterChip('Hari Ini', 'today'),
                _buildFilterChip('Minggu Ini', 'week'),
                _buildFilterChip('Bulan Ini', 'month'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: AppConstants.spacingS),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == value,
        onSelected: (selected) => setState(() => _filter = value),
        selectedColor: AppConstants.primaryColor,
        labelStyle: TextStyle(
          color: _filter == value ? Colors.white : null,
        ),
      ),
    );
  }

  Widget _buildStatistics(List<SignModel> filteredItems) {
    final totalTranslations = filteredItems.length;
    final avgConfidence = filteredItems.isEmpty
        ? 0.0
        : filteredItems
        .map((e) => e.confidence)
        .reduce((a, b) => a + b) /
        filteredItems.length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusL),
        boxShadow: AppConstants.cardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            Icons.translate_rounded,
            'Total Translasi',
            '$totalTranslations',
            AppConstants.primaryColor,
          ),
          _buildStatItem(
            Icons.analytics_rounded,
            'Rata-rata Akurasi',
            '${(avgConfidence * 100).toStringAsFixed(1)}%',
            AppConstants.successColor,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: AppConstants.spacingS),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildHistoryList(
      List<SignModel> filteredItems, Map<String, List<SignModel>> groupedItems) {
    if (filteredItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_toggle_off_rounded,
              size: 80,
              color: AppConstants.textSecondary.withOpacity(0.3),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Text(
              _searchQuery.isEmpty
                  ? 'Belum ada riwayat translasi'
                  : 'Tidak ditemukan hasil untuk "$_searchQuery"',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      children: [
        ...groupedItems.entries.map((entry) {
          final date = DateFormat('dd MMMM yyyy').format(DateTime.parse(entry.key));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingM),
                child: Text(
                  date,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppConstants.textSecondary,
                    fontSize: 16,
                  ),
                ),
              ),
              ...entry.value.map((item) {
                return HistoryItemCard(
                  historyItem: item,
                  onTap: () {
                    // Navigate to details or result page
                    // Navigator.pushNamed(...)
                  },
                  onDelete: () {
                    ref.read(historyProvider.notifier).removeHistory(item.id);
                  },
                );
              }),
              const SizedBox(height: AppConstants.spacingL),
            ],
          );
        }),
      ],
    );
  }
}