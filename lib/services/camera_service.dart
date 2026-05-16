import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraService {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  CameraController? get controller => _controller;

  /// Rotation du capteur caméra (0, 90, 180, 270)
  /// Utilisé pour corriger la rotation InputImage pour MLKit
  int? get sensorOrientation => _selectedCamera?.sensorOrientation;

  /// Caméra sélectionnée (stockée pour accès à sensorOrientation)
  CameraDescription? _selectedCamera;

  /// Demande la permission caméra
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Initialise la caméra arrière
  Future<bool> initializeCamera() async {
    try {
      // Vérifier la permission
      final hasPermission = await requestCameraPermission();
      if (!hasPermission) {
        return false;
      }

      // Obtenir les caméras disponibles
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        return false;
      }

      // Sélectionner la caméra arrière
      final backCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras!.first,
      );

      // Stocker la caméra sélectionnée pour sensorOrientation
      _selectedCamera = backCamera;

      // Initialiser le contrôleur
      _controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup
            .nv21, // NV21 requis par MLKit/MediaPipe sur Android
      );

      await _controller!.initialize();
      _isInitialized = true;
      return true;
    } catch (e) {
      print('Erreur initialisation caméra: $e');
      return false;
    }
  }

  /// Démarre le streaming d'images pour l'analyse
  Future<void> startImageStream(Function(CameraImage) onImage) async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }

    await _controller!.startImageStream(onImage);
  }

  /// Arrête le streaming d'images
  Future<void> stopImageStream() async {
    if (_controller == null || !_controller!.value.isStreamingImages) {
      return;
    }

    await _controller!.stopImageStream();
  }

  /// Libère les ressources de la caméra
  Future<void> dispose() async {
    if (_controller != null) {
      if (_controller!.value.isStreamingImages) {
        await _controller!.stopImageStream();
      }
      await _controller!.dispose();
      _controller = null;
      _isInitialized = false;
    }
  }
}
