import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/scan_page.dart';
import 'presentation/pages/history_page.dart';
import 'presentation/pages/result_page.dart';
import 'presentation/pages/settings_page.dart';
import 'presentation/pages/tutorial_page.dart';
// Import halaman lain jika sudah ada filenya

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppConstants.primaryColor,
        scaffoldBackgroundColor: AppConstants.backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConstants.primaryColor,
          primary: AppConstants.primaryColor,
          secondary: AppConstants.secondaryColor,
          error: AppConstants.errorColor,
        ),
        useMaterial3: true,
        fontFamily: 'Poppins', // Pastikan font sudah didaftarkan di pubspec.yaml jika pakai
        appBarTheme: const AppBarTheme(
          backgroundColor: AppConstants.surfaceColor,
          foregroundColor: AppConstants.textPrimary,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      // Tentukan rute awal
      initialRoute: '/',

      // DAFTARKAN RUTE DI SINI
      routes: {
        '/': (context) => const HomePage(),
        '/scan': (context) => const ScanPage(),
        '/history': (context) => const HistoryPage(),
        // Placeholder untuk halaman yang belum kamu buat kodenya
        '/settings': (context) => const SettingsPage(),
        '/tutorial': (context) => const TutorialPage(),
      },

      // Gunakan onGenerateRoute untuk rute yang butuh kirim data (arguments)
      onGenerateRoute: (settings) {
        if (settings.name == '/result') {
          // Ambil arguments yang dikirim dari ScanPage/HistoryPage
          final args = settings.arguments as Map<String, dynamic>?;

          if (args != null) {
            return MaterialPageRoute(
              builder: (context) => ResultPage(result: args),
            );
          }
          // Fallback jika args null (opsional)
          return _errorRoute();
        }
        return null;
      },
    );
  }

  MaterialPageRoute _errorRoute() {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Halaman tidak ditemukan atau data kurang')),
      ),
    );
  }
}

// Widget Sementara untuk halaman yang belum ada (Settings & Tutorial)
// Hapus class ini nanti jika kamu sudah membuat file aslinya
class PlaceholderPage extends StatelessWidget {
  final String title;
  const PlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction_rounded, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('$title Segera Hadir', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}