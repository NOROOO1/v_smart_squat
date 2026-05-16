# Prompt — Migration complète vers MediaPipe Tasks Flutter (précision maximale)

---

## Prompt à coller dans Claude Code / Cursor

```
You are a senior Flutter + MediaPipe expert.

I want to FULLY migrate my Flutter pose detection app from google_mlkit_pose_detection
to the REAL MediaPipe Tasks Flutter SDK (mediapipe_task_vision) which uses my
.task files (pose_landmarker_lite.task / full / heavy) for maximum landmark precision.

I already have the .task files in assets/models/. My goal is 33 precise 3D landmarks
with visibility scores, using MediaPipe's actual neural network models.

Read ALL files in lib/ before starting. Then apply the full migration below.

══════════════════════════════════════════════════════════════
STEP 1 — pubspec.yaml
══════════════════════════════════════════════════════════════

Replace:
  google_mlkit_pose_detection: ^0.x.x   # ← REMOVE

Add:
  mediapipe_task_vision: ^0.10.14
  mediapipe_core: ^0.10.14

Keep flutter assets section:
  flutter:
    assets:
      - assets/models/pose_landmarker_lite.task
      - assets/models/pose_landmarker_full.task
      - assets/models/pose_landmarker_heavy.task

══════════════════════════════════════════════════════════════
STEP 2 — android/app/build.gradle
══════════════════════════════════════════════════════════════

Set minimum SDK to 24 (required by MediaPipe):
  android {
    defaultConfig {
      minSdkVersion 24   // ← change from 21 to 24
    }
  }

Add aaptOptions to include .task files in APK:
  android {
    aaptOptions {
      noCompress "tflite"
      noCompress "task"
    }
  }

══════════════════════════════════════════════════════════════
STEP 3 — Réécrire pose_detection_service.dart (COMPLET)
══════════════════════════════════════════════════════════════

Replace the ENTIRE file with this implementation:

```dart
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:mediapipe_core/mediapipe_core.dart';
import 'package:mediapipe_task_vision/mediapipe_task_vision.dart';

/// Landmark point with normalized coordinates (0.0–1.0) and visibility
class PoseLandmarkPoint {
  final double x;          // normalized 0.0–1.0
  final double y;          // normalized 0.0–1.0
  final double z;          // depth (relative, negative = in front of camera)
  final double visibility; // confidence 0.0–1.0

  const PoseLandmarkPoint({
    required this.x,
    required this.y,
    required this.z,
    required this.visibility,
  });
}

/// MediaPipe pose landmark indices (33 total)
class PoseLandmarks {
  static const nose            = 0;
  static const leftEyeInner   = 1;
  static const leftEye        = 2;
  static const leftEyeOuter   = 3;
  static const rightEyeInner  = 4;
  static const rightEye       = 5;
  static const rightEyeOuter  = 6;
  static const leftEar        = 7;
  static const rightEar       = 8;
  static const mouthLeft      = 9;
  static const mouthRight     = 10;
  static const leftShoulder   = 11;
  static const rightShoulder  = 12;
  static const leftElbow      = 13;
  static const rightElbow     = 14;
  static const leftWrist      = 15;
  static const rightWrist     = 16;
  static const leftPinky      = 17;
  static const rightPinky     = 18;
  static const leftIndex      = 19;
  static const rightIndex     = 20;
  static const leftThumb      = 21;
  static const rightThumb     = 22;
  static const leftHip        = 23;
  static const rightHip       = 24;
  static const leftKnee       = 25;
  static const rightKnee      = 26;
  static const leftAnkle      = 27;
  static const rightAnkle     = 28;
  static const leftHeel       = 29;
  static const rightHeel      = 30;
  static const leftFootIndex  = 31;
  static const rightFootIndex = 32;

  // Skeleton connections for drawing
  static const connections = [
    // Face
    [0, 1], [1, 2], [2, 3], [3, 7],
    [0, 4], [4, 5], [5, 6], [6, 8],
    [9, 10],
    // Upper body
    [11, 12],
    [11, 13], [13, 15], [15, 17], [15, 19], [15, 21],
    [12, 14], [14, 16], [16, 18], [16, 20], [16, 22],
    // Torso
    [11, 23], [12, 24], [23, 24],
    // Left leg
    [23, 25], [25, 27], [27, 29], [27, 31], [29, 31],
    // Right leg
    [24, 26], [26, 28], [28, 30], [28, 32], [30, 32],
  ];
}

class PoseDetectionService {
  PoseLandmarker? _poseLandmarker;
  bool _isInitialized = false;
  bool _isProcessing = false;

  // Callback: called on every frame with 33 landmarks (or null if no pose)
  Function(List<PoseLandmarkPoint>?)? onPoseDetected;

  /// Initialize with the chosen model precision
  Future<void> initialize({
    String model = 'lite', // 'lite', 'full', or 'heavy'
    int numPoses = 1,
    double minPoseDetectionConfidence = 0.5,
    double minPosePresenceConfidence = 0.5,
    double minTrackingConfidence = 0.5,
  }) async {
    assert(['lite', 'full', 'heavy'].contains(model),
      'model must be lite, full, or heavy');

    final options = PoseLandmarkerOptions(
      baseOptions: BaseOptions(
        modelAssetPath: 'assets/models/pose_landmarker_$model.task',
      ),
      runningMode: RunningMode.liveStream,
      numPoses: numPoses,
      minPoseDetectionConfidence: minPoseDetectionConfidence,
      minPosePresenceConfidence: minPosePresenceConfidence,
      minTrackingConfidence: minTrackingConfidence,
      resultListener: _onResult,
      errorListener: _onError,
    );

    _poseLandmarker = await PoseLandmarker.create(options: options);
    _isInitialized = true;
  }

  /// Process one camera frame (call this from imageStream)
  Future<void> processFrame(CameraImage image, int timestamp) async {
    if (!_isInitialized || _isProcessing || _poseLandmarker == null) return;
    _isProcessing = true;

    try {
      final mpImage = _cameraImageToMPImage(image);
      await _poseLandmarker!.detectAsync(mpImage, timestamp);
    } catch (e) {
      debugPrint('[MediaPipe] processFrame error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  /// Convert CameraImage (YUV420) to MPImage for MediaPipe
  MPImage _cameraImageToMPImage(CameraImage image) {
    // Concatenate all YUV planes into a single Uint8List
    final allBytes = <int>[];
    for (final plane in image.planes) {
      allBytes.addAll(plane.bytes);
    }
    final bytes = Uint8List.fromList(allBytes);

    return MPImage.fromBytes(
      bytes: bytes,
      width: image.width,
      height: image.height,
      format: MPImageFormat.nv21, // Android YUV420 format
    );
  }

  /// Called by MediaPipe on each frame result
  void _onResult(PoseLandmarkerResult result, MPImage image, int timestamp) {
    if (result.landmarks.isEmpty) {
      onPoseDetected?.call(null);
      return;
    }

    // Convert MediaPipe NormalizedLandmark → PoseLandmarkPoint
    final landmarks = result.landmarks.first.map((lm) {
      return PoseLandmarkPoint(
        x: lm.x.clamp(0.0, 1.0),          // already normalized ✅
        y: lm.y.clamp(0.0, 1.0),          // already normalized ✅
        z: lm.z,
        visibility: lm.visibility ?? 0.0,
      );
    }).toList();

    onPoseDetected?.call(landmarks);
  }

  void _onError(Object error, StackTrace? stackTrace) {
    debugPrint('[MediaPipe] Error: $error');
    debugPrint(stackTrace?.toString());
  }

  void dispose() {
    _poseLandmarker?.close();
    _poseLandmarker = null;
    _isInitialized = false;
  }
}
```

══════════════════════════════════════════════════════════════
STEP 4 — Réécrire pose_painter.dart (COMPLET)
══════════════════════════════════════════════════════════════

Replace with:

```dart
import 'package:flutter/material.dart';
import '../services/pose_detection_service.dart';

class PosePainter extends CustomPainter {
  final List<PoseLandmarkPoint>? landmarks;
  final double visibilityThreshold;

  PosePainter({
    required this.landmarks,
    this.visibilityThreshold = 0.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks == null || landmarks!.isEmpty) return;

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.75)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.fill;

    final hiddenPaint = Paint()
      ..color = Colors.red.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    // Helper: get Offset from landmark index
    Offset? getPoint(int index) {
      if (index >= landmarks!.length) return null;
      final lm = landmarks![index];
      if (lm.visibility < visibilityThreshold) return null;
      return Offset(lm.x * size.width, lm.y * size.height);
    }

    // 1. Draw skeleton connections first (below dots)
    for (final conn in PoseLandmarks.connections) {
      final a = getPoint(conn[0]);
      final b = getPoint(conn[1]);
      if (a != null && b != null) {
        canvas.drawLine(a, b, linePaint);
      }
    }

    // 2. Draw landmark dots on top
    for (int i = 0; i < landmarks!.length; i++) {
      final lm = landmarks![i];
      final offset = Offset(lm.x * size.width, lm.y * size.height);
      final radius = i == PoseLandmarks.nose ? 6.0 : 4.0;

      if (lm.visibility >= visibilityThreshold) {
        canvas.drawCircle(offset, radius, dotPaint);
        // White border
        canvas.drawCircle(offset, radius,
          Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.5);
      } else {
        canvas.drawCircle(offset, radius * 0.6, hiddenPaint);
      }
    }
  }

  @override
  bool shouldRepaint(PosePainter old) =>
    old.landmarks != landmarks ||
    old.visibilityThreshold != visibilityThreshold;
}
```

══════════════════════════════════════════════════════════════
STEP 5 — Mettre à jour camera_view.dart / calibration_screen.dart
══════════════════════════════════════════════════════════════

Update the camera screen to use the new service:

```dart
class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  final _poseService = PoseDetectionService();
  List<PoseLandmarkPoint>? _landmarks;
  int _frameTimestamp = 0;

  @override
  void initState() {
    super.initState();
    _initAll();
  }

  Future<void> _initAll() async {
    // Init camera
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.high,
      imageFormatGroup: ImageFormatGroup.nv21, // Android NV21 for MediaPipe
    );
    await _controller.initialize();

    // Init MediaPipe (choose 'lite' for speed, 'full' for precision)
    await _poseService.initialize(
      model: 'full',  // ← change to 'heavy' for maximum precision
      minPoseDetectionConfidence: 0.6,
      minTrackingConfidence: 0.6,
    );

    // Hook callback
    _poseService.onPoseDetected = (landmarks) {
      if (mounted) setState(() => _landmarks = landmarks);
    };

    // Start frame stream
    await _controller.startImageStream((CameraImage image) {
      _frameTimestamp++;
      _poseService.processFrame(image, _frameTimestamp);
    });

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(_controller),
        CustomPaint(
          painter: PosePainter(
            landmarks: _landmarks,
            visibilityThreshold: 0.5,
          ),
          size: Size.infinite,
        ),
        if (_landmarks == null)
          const Positioned(
            bottom: 32, left: 0, right: 0,
            child: Center(child: Text('Positionnez-vous devant la caméra',
              style: TextStyle(color: Colors.white70))),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.stopImageStream();
    _controller.dispose();
    _poseService.dispose();
    super.dispose();
  }
}
```

══════════════════════════════════════════════════════════════
STEP 6 — Mettre à jour les calculs d'angles (live_analysis)
══════════════════════════════════════════════════════════════

If you calculate joint angles (e.g. knee angle for squat detection),
update to use the new PoseLandmarkPoint structure.
The landmark indices are defined in PoseLandmarks class:

Example — knee angle calculation:
```dart
double calculateKneeAngle(List<PoseLandmarkPoint> lms) {
  final hip   = lms[PoseLandmarks.leftHip];
  final knee  = lms[PoseLandmarks.leftKnee];
  final ankle = lms[PoseLandmarks.leftAnkle];

  // Only calculate if all landmarks are visible
  if (hip.visibility < 0.5 || knee.visibility < 0.5 || ankle.visibility < 0.5) {
    return -1; // invalid
  }

  return _angleBetween(
    Offset(hip.x, hip.y),
    Offset(knee.x, knee.y),
    Offset(ankle.x, ankle.y),
  );
}

double _angleBetween(Offset a, Offset b, Offset c) {
  final ab = Offset(a.dx - b.dx, a.dy - b.dy);
  final cb = Offset(c.dx - b.dx, c.dy - b.dy);
  final dot = ab.dx * cb.dx + ab.dy * cb.dy;
  final cross = ab.dx * cb.dy - ab.dy * cb.dx;
  return (math.atan2(cross.abs(), dot) * 180 / math.pi);
}
```

══════════════════════════════════════════════════════════════
INSTRUCTIONS
══════════════════════════════════════════════════════════════

1. Read ALL files in lib/ first.
2. Apply STEP 1 → STEP 6 in order.
3. Preserve all existing exercise logic, screen navigation, and UI design.
4. Only replace the detection engine and landmark data structures.
5. Run: flutter analyze lib/ → must return zero errors.
6. Run: flutter pub get after pubspec changes.
7. Show each modified file with BEFORE/AFTER for changed sections only.
```

---

## Choix du modèle selon vos besoins

| Modèle | Fichier | Précision | Vitesse | Cas d'usage |
|---|---|---|---|---|
| **Lite** | `pose_landmarker_lite.task` | Bonne | Très rapide | Feedback temps réel |
| **Full** | `pose_landmarker_full.task` | Très bonne | Moyenne | **Recommandé (squat)** |
| **Heavy** | `pose_landmarker_heavy.task` | Maximale | Lente | Analyse offline / précision max |

---

## Checklist de validation après migration

```
MEDIAPIPE
✅ mediapipe_task_vision dans pubspec.yaml
✅ minSdkVersion 24 dans build.gradle
✅ aaptOptions noCompress "task" dans build.gradle
✅ flutter pub get sans erreur

LANDMARKS
✅ x, y ∈ [0.0, 1.0] (normalisés nativement par MediaPipe)
✅ visibility score disponible sur chaque landmark
✅ 33 landmarks retournés par frame
✅ Points affichés sur le corps dans la preview caméra
✅ Skeleton (connexions) visible entre articulations

PERFORMANCE
✅ FPS stable en RunningMode.liveStream
✅ Pas de jank UI (isProcessing guard actif)
✅ dispose() appelé sur poseLandmarker et controller

ANGLES
✅ Knee/hip/shoulder angles calculés avec nouveaux indices
✅ Calcul ignoré si visibility < 0.5
```

---

## Commandes à lancer

```bash
flutter pub get
flutter analyze lib/
flutter run --debug
```
