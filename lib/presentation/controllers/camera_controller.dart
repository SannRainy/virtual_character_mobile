import 'package:camera/camera.dart';
import 'package:flutter_riverpod/legacy.dart';

// State definition containing the Controller and Status
class CameraState {
  final CameraController? controller;
  final List<CameraDescription> availableCameras;
  final bool isInitialized;
  final bool isRecording;
  final FlashMode flashMode;
  final String? error;
  final int selectedCameraIndex;

  const CameraState({
    this.controller,
    this.availableCameras = const [],
    this.isInitialized = false,
    this.isRecording = false,
    this.flashMode = FlashMode.off,
    this.error,
    this.selectedCameraIndex = 0,
  });

  CameraState copyWith({
    CameraController? controller,
    List<CameraDescription>? availableCameras,
    bool? isInitialized,
    bool? isRecording,
    FlashMode? flashMode,
    String? error,
    int? selectedCameraIndex,
  }) {
    return CameraState(
      controller: controller ?? this.controller,
      availableCameras: availableCameras ?? this.availableCameras,
      isInitialized: isInitialized ?? this.isInitialized,
      isRecording: isRecording ?? this.isRecording,
      flashMode: flashMode ?? this.flashMode,
      error: error, // Error is not persisted by default unless explicitly passed
      selectedCameraIndex: selectedCameraIndex ?? this.selectedCameraIndex,
    );
  }
}

// Unified Provider for Logic and State
final cameraProvider = StateNotifierProvider.autoDispose<CameraNotifier, CameraState>(
      (ref) => CameraNotifier(),
);

class CameraNotifier extends StateNotifier<CameraState> {
  CameraNotifier() : super(const CameraState()) {
    initializeCamera();
  }

  Future<void> initializeCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        state = state.copyWith(error: 'No cameras found');
        return;
      }

      await _initController(cameras.first, cameras);
    } catch (e) {
      state = state.copyWith(error: 'Failed to initialize camera: $e');
    }
  }

  Future<void> _initController(
      CameraDescription cameraDescription,
      List<CameraDescription> cameras, {
        int index = 0,
      }) async {
    // Dispose previous controller if exists
    final oldController = state.controller;
    if (oldController != null) {
      await oldController.dispose();
    }

    final controller = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();

      // Set initial flash mode if available
      try {
        await controller.setFlashMode(FlashMode.off);
      } catch (_) {}

      state = state.copyWith(
        controller: controller,
        availableCameras: cameras,
        isInitialized: true,
        selectedCameraIndex: index,
        flashMode: FlashMode.off,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: 'Camera Error: $e');
    }
  }

  Future<void> switchCamera() async {
    if (state.availableCameras.length < 2 || !state.isInitialized) return;

    try {
      final nextIndex = (state.selectedCameraIndex + 1) % state.availableCameras.length;
      final nextCamera = state.availableCameras[nextIndex];

      // Re-initialize with new camera
      state = state.copyWith(isInitialized: false);
      await _initController(nextCamera, state.availableCameras, index: nextIndex);

    } catch (e) {
      state = state.copyWith(error: 'Failed to switch camera: $e');
    }
  }

  Future<void> toggleFlash() async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return;

    try {
      final newMode = state.flashMode == FlashMode.torch
          ? FlashMode.off
          : FlashMode.torch;

      await controller.setFlashMode(newMode);
      state = state.copyWith(flashMode: newMode);
    } catch (e) {
      state = state.copyWith(error: 'Flash Error: $e');
    }
  }

  Future<XFile?> takePicture() async {
    final controller = state.controller;
    if (controller == null || !controller.value.isInitialized) return null;

    if (controller.value.isTakingPicture) return null;

    try {
      final XFile image = await controller.takePicture();
      return image;
    } catch (e) {
      state = state.copyWith(error: 'Capture Error: $e');
      return null;
    }
  }

  @override
  void dispose() {
    state.controller?.dispose();
    super.dispose();
  }
}