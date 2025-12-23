
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart'; // Pastikan package ini ada di pubspec.yaml
import 'package:sign_language_scanner/core/constants.dart';

import '../controllers/camera_controller.dart'; // Sesuaikan path

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Daftarkan observer untuk menangani lifecycle aplikasi (background/foreground)
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notifier = ref.read(cameraProvider.notifier);

    // Matikan kamera saat aplikasi tidak aktif untuk hemat resource & cegah crash
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      // Logic dispose controller bisa ditambahkan di notifier jika perlu,
      // tapi minimal jangan panggil setState/update UI kamera di sini.
    } else if (state == AppLifecycleState.resumed) {
      // Re-initialize jika diperlukan
      notifier.initializeCamera();
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null && mounted) {
        _processAndNavigate(image.path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil gambar: $e')),
      );
    }
  }

  Future<void> _captureImage() async {
    final notifier = ref.read(cameraProvider.notifier);
    final XFile? image = await notifier.takePicture();

    if (image != null && mounted) {
      _processAndNavigate(image.path);
    }
  }

  void _processAndNavigate(String imagePath) {
    // Navigasi ke ResultPage.
    // Catatan: Detection logic seharusnya terjadi di ResultPage atau service terpisah,
    // jangan membebani UI thread ScanPage dengan pemrosesan ML berat.
    Navigator.pushNamed(
      context,
      '/result',
      arguments: {
        'imagePath': imagePath,
        // Kirim data kosong/dummy, biarkan ResultPage yang memproses ML
        // agar UX terasa instan ("Snappy")
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan provider state object, bukan Future
    final cameraState = ref.watch(cameraProvider);
    final notifier = ref.read(cameraProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Camera View Layer
          if (cameraState.error != null)
            _buildErrorWidget(cameraState.error!)
          else if (!cameraState.isInitialized || cameraState.controller == null)
            const Center(child: CircularProgressIndicator())
          else
            SizedBox.expand(
              child: CameraPreview(cameraState.controller!),
            ),

          // 2. UI Overlay Layer (AppBar transparan custom)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingM),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  ),
                  const Text(
                    'Scan Bahasa Isyarat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                    ),
                  ),
                  IconButton(
                    onPressed: () => notifier.toggleFlash(),
                    icon: Icon(
                      cameraState.flashMode == FlashMode.torch
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Guide Layer
          if (cameraState.isInitialized) _buildOverlayGuide(),

          // 4. Control Panel Layer (Bottom)
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildControlPanel(context, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlayGuide() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppConstants.primaryColor.withOpacity(0.8),
                width: 2,
              ),
            ),
            child: Stack(
              children: [
                // Sudut-sudut penanda
                ..._buildCornerMarkers(),

                // Icon tengah transparan (DIPERBAIKI)
                Center(
                  child: Icon(
                    Icons.pan_tool_rounded, // Ganti hand_gesture_rounded ke ini
                    size: 80,
                    color: Colors.white.withOpacity(0.2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingM,
              vertical: AppConstants.spacingS,
            ),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Posisikan tangan di dalam kotak',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCornerMarkers() {
    const double size = 30;
    const double thickness = 4;
    const Color color = AppConstants.primaryColor;

    return [
      // Top Left
      Positioned(
        top: -2, left: -2,
        child: Container(
          width: size, height: size,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: color, width: thickness),
              left: BorderSide(color: color, width: thickness),
            ),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(24)),
          ),
        ),
      ),
      // Top Right
      Positioned(
        top: -2, right: -2,
        child: Container(
          width: size, height: size,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: color, width: thickness),
              right: BorderSide(color: color, width: thickness),
            ),
            borderRadius: BorderRadius.only(topRight: Radius.circular(24)),
          ),
        ),
      ),
      // Bottom Left
      Positioned(
        bottom: -2, left: -2,
        child: Container(
          width: size, height: size,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: color, width: thickness),
              left: BorderSide(color: color, width: thickness),
            ),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24)),
          ),
        ),
      ),
      // Bottom Right
      Positioned(
        bottom: -2, right: -2,
        child: Container(
          width: size, height: size,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: color, width: thickness),
              right: BorderSide(color: color, width: thickness),
            ),
            borderRadius: BorderRadius.only(bottomRight: Radius.circular(24)),
          ),
        ),
      ),
    ];
  }

  Widget _buildControlPanel(BuildContext context, dynamic notifier) {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black, Colors.transparent],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Gallery
          _buildCircleButton(
            icon: Icons.image_rounded,
            label: 'Galeri',
            onTap: _pickFromGallery,
          ),

          // Capture (Main)
          GestureDetector(
            onTap: _captureImage,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: AppConstants.primaryColor,
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.primaryColor.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.camera_rounded,
                  color: AppConstants.primaryColor, size: 32),
            ),
          ),

          // Switch Camera
          _buildCircleButton(
            icon: Icons.flip_camera_ios_rounded,
            label: 'Balik',
            onTap: () => notifier.switchCamera(),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
            ),
            child: IconButton(
              onPressed: onTap,
              icon: Icon(icon, color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.broken_image_rounded, size: 64, color: Colors.white54),
            const SizedBox(height: 16),
            Text(
              'Kamera Bermasalah',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.read(cameraProvider.notifier).initializeCamera();
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}