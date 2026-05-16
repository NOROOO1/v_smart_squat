import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

// ─────────────────────────────────────────────────────────────────────────────
// LANDMARK POINT — Coordonnées 0.0–1.0 (normalisées par MLKit/MediaPipe)
// ─────────────────────────────────────────────────────────────────────────────

class PoseLandmarkPoint {
  final double x;
  final double y;
  final double z;
  final double visibility;

  const PoseLandmarkPoint({
    required this.x,
    required this.y,
    this.z = 0.0,
    this.visibility = 1.0,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// INDICES MEDIAPIPE (33 landmarks) — Mapping MLKit → MediaPipe
// ─────────────────────────────────────────────────────────────────────────────

class PoseLandmarks {
  static const nose = 0;
  static const leftEyeInner = 1;
  static const leftEye = 2;
  static const leftEyeOuter = 3;
  static const rightEyeInner = 4;
  static const rightEye = 5;
  static const rightEyeOuter = 6;
  static const leftEar = 7;
  static const rightEar = 8;
  static const mouthLeft = 9;
  static const mouthRight = 10;
  static const leftShoulder = 11;
  static const rightShoulder = 12;
  static const leftElbow = 13;
  static const rightElbow = 14;
  static const leftWrist = 15;
  static const rightWrist = 16;
  static const leftPinky = 17;
  static const rightPinky = 18;
  static const leftIndex = 19;
  static const rightIndex = 20;
  static const leftThumb = 21;
  static const rightThumb = 22;
  static const leftHip = 23;
  static const rightHip = 24;
  static const leftKnee = 25;
  static const rightKnee = 26;
  static const leftAnkle = 27;
  static const rightAnkle = 28;
  static const leftHeel = 29;
  static const rightHeel = 30;
  static const leftFootIndex = 31;
  static const rightFootIndex = 32;

  /// Connexions squelette — points disponibles dans MLKit
  static const connections = [
    // Épaules / bras
    [leftShoulder, rightShoulder],
    [leftShoulder, leftElbow], [leftElbow, leftWrist],
    [rightShoulder, rightElbow], [rightElbow, rightWrist],
    // Torse
    [leftShoulder, leftHip], [rightShoulder, rightHip],
    [leftHip, rightHip],
    // Jambes
    [leftHip, leftKnee], [leftKnee, leftAnkle],
    [rightHip, rightKnee], [rightKnee, rightAnkle],
    [leftAnkle, leftHeel], [leftHeel, leftFootIndex],
    [rightAnkle, rightHeel], [rightHeel, rightFootIndex],
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// RÉSULTAT D'ANALYSE — Angles + erreurs sagittales
// ─────────────────────────────────────────────────────────────────────────────

class PoseAnalysisResult {
  /// Landmarks indexés (33 éléments)
  final List<PoseLandmarkPoint> landmarks;

  /// Angles sagittaux
  final double kneeAngle;
  final double trunkAngle;
  final double ankleAngle;

  /// Métriques
  final int repetitions;
  final String stage;
  final String depth;
  final List<String> errors;
  final double positionScore;
  final bool poseDetected;

  const PoseAnalysisResult({
    required this.landmarks,
    this.kneeAngle = 180.0,
    this.trunkAngle = 0.0,
    this.ankleAngle = 90.0,
    this.repetitions = 0,
    this.stage = 'up',
    this.depth = 'NOK',
    this.errors = const [],
    this.positionScore = 0.0,
    this.poseDetected = false,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// SERVICE DE DÉTECTION — MLKit PoseDetector (MediaPipe sous le hood)
// Précision maximale avec modèle accurate
// ─────────────────────────────────────────────────────────────────────────────

class PoseDetectionService {
  PoseDetector? _poseDetector;
  bool _isInitialized = false;
  bool _isProcessing = false;

  /// Callback appelé à chaque frame avec résultat complet
  Function(PoseAnalysisResult)? onPoseDetected;

  // Compteur de répétitions
  int _repetitions = 0;
  String _stage = 'up';

  // Seuils sagittaux
  static const double _kneeAngleDown = 100.0;
  static const double _trunkErrorThreshold = 45.0;
  static const double _depthThreshold = 90.0;

  // Modèle utilisé
  String _currentModel = 'accurate';

  // Rotation de la caméra (pour correction landscape/portrait)
  double _cameraRotation = 0.0;

  /// Initialiser le détecteur de pose
  /// model: 'accurate' (MediaPipe Pose, plus précis) ou 'lite' (plus rapide, utilise defaultModel)
  Future<bool> initialize({
    String model = 'accurate',
  }) async {
    try {
      assert(['accurate', 'lite'].contains(model),
          'model must be accurate or lite');

      _currentModel = model;

      final PoseDetectorOptions options = PoseDetectorOptions(
        mode: PoseDetectionMode.stream,
        model: PoseDetectionModel.accurate,
      );

      _poseDetector = PoseDetector(options: options);
      _isInitialized = true;
      debugPrint(
          '[PoseDetectionService] MLKit PoseDetector initialisé — modèle: $_currentModel (MediaPipe sous le hood)');
      return true;
    } catch (e) {
      debugPrint('[PoseDetectionService] Erreur initialisation: $e');
      return false;
    }
  }

  bool get isInitialized => _isInitialized;
  String get currentModel => _currentModel;

  /// Définir la rotation de la caméra (en degrés)
  /// Appelé depuis le widget après initialisation de la caméra
  void setCameraRotation(double rotationDegrees) {
    _cameraRotation = rotationDegrees;
    debugPrint(
        '[PoseDetectionService] Rotation caméra définie: $rotationDegrees°');
  }

  // ── Méthode principale — appelée depuis imageStream ─────────────────────

  /// Envoyer une frame caméra au détecteur
  Future<void> processFrame(CameraImage image, int timestamp) async {
    if (!_isInitialized ||
        _poseDetector == null ||
        _isProcessing ||
        onPoseDetected == null) {
      return;
    }
    _isProcessing = true;

    try {
      final inputImage = _buildInputImage(image);
      if (inputImage == null) {
        _isProcessing = false;
        return;
      }

      final poses = await _poseDetector!.processImage(inputImage);
      _isProcessing = false;

      if (poses.isEmpty) {
        // Aucune pose détectée — retourner résultat vide
        final emptyResult = _buildEmptyResult();
        onPoseDetected?.call(emptyResult);
        return;
      }

      // Extraire landmarks → List<PoseLandmarkPoint> (33 éléments)
      final landmarks =
          _extractLandmarksAsList(poses.first, image.width, image.height);

      // Construire le résultat complet
      final result = _buildResult(landmarks);
      onPoseDetected?.call(result);
    } catch (e) {
      _isProcessing = false;
      debugPrint('[PoseDetectionService] processFrame error: $e');
    }
  }

  // ── Construction InputImage ───────────────────────────────────────────────

  /// Convertir la rotation en degrés vers InputImageRotation
  InputImageRotation _getInputImageRotation() {
    switch (_cameraRotation) {
      case 0.0:
        return InputImageRotation.rotation0deg;
      case 90.0:
        return InputImageRotation.rotation90deg;
      case 180.0:
        return InputImageRotation.rotation180deg;
      case 270.0:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  InputImage? _buildInputImage(CameraImage image) {
    try {
      final format = InputImageFormatValue.fromRawValue(image.format.raw);
      if (format == null) return null;

      // Utiliser la rotation réelle de la caméra (crucial pour landscape)
      final rotation = _getInputImageRotation();

      final metadata = InputImageMetadata(
        size: ui.Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      );

      final allBytes = WriteBuffer();
      for (final plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }

      return InputImage.fromBytes(
          bytes: allBytes.done().buffer.asUint8List(), metadata: metadata);
    } catch (e) {
      debugPrint('[PoseDetectionService] Erreur buildInputImage: $e');
      return null;
    }
  }

  // ── Extraction → List indexée (33 éléments, mapping MLKit → MediaPipe) ────

  /// Convertir les landmarks MLKit en List<PoseLandmarkPoint> indexée
  /// Les positions non-disponibles dans MLKit sont remplies avec des points vides
  List<PoseLandmarkPoint> _extractLandmarksAsList(
    Pose pose,
    int imageWidth,
    int imageHeight,
  ) {
    // Liste de 33 éléments (certaines positions seront vides)
    final result = List<PoseLandmarkPoint?>.filled(33, null);

    // Mapping MLKit → MediaPipe indices
    final mapping = {
      PoseLandmarkType.nose: PoseLandmarks.nose,
      PoseLandmarkType.leftShoulder: PoseLandmarks.leftShoulder,
      PoseLandmarkType.rightShoulder: PoseLandmarks.rightShoulder,
      PoseLandmarkType.leftElbow: PoseLandmarks.leftElbow,
      PoseLandmarkType.rightElbow: PoseLandmarks.rightElbow,
      PoseLandmarkType.leftWrist: PoseLandmarks.leftWrist,
      PoseLandmarkType.rightWrist: PoseLandmarks.rightWrist,
      PoseLandmarkType.leftHip: PoseLandmarks.leftHip,
      PoseLandmarkType.rightHip: PoseLandmarks.rightHip,
      PoseLandmarkType.leftKnee: PoseLandmarks.leftKnee,
      PoseLandmarkType.rightKnee: PoseLandmarks.rightKnee,
      PoseLandmarkType.leftAnkle: PoseLandmarks.leftAnkle,
      PoseLandmarkType.rightAnkle: PoseLandmarks.rightAnkle,
      PoseLandmarkType.leftHeel: PoseLandmarks.leftHeel,
      PoseLandmarkType.rightHeel: PoseLandmarks.rightHeel,
      PoseLandmarkType.leftFootIndex: PoseLandmarks.leftFootIndex,
      PoseLandmarkType.rightFootIndex: PoseLandmarks.rightFootIndex,
    };

    for (final entry in mapping.entries) {
      final lm = pose.landmarks[entry.key];
      if (lm != null && lm.likelihood > 0.3) {
        result[entry.value] = PoseLandmarkPoint(
          x: lm.x / imageWidth, // normaliser x
          y: lm.y / imageHeight, // normaliser y
          z: lm.z,
          visibility: lm.likelihood,
        );
      }
    }

    // Remplacer les nulls par des points vides
    return result
        .map((lm) =>
            lm ?? const PoseLandmarkPoint(x: 0, y: 0, z: 0, visibility: 0.0))
        .toList();
  }

  // ── Résultat vide (aucune pose détectée) ──────────────────────────────────

  PoseAnalysisResult _buildEmptyResult() {
    final emptyLandmarks = List<PoseLandmarkPoint>.generate(
      33,
      (i) => const PoseLandmarkPoint(x: 0, y: 0, z: 0, visibility: 0.0),
    );

    return PoseAnalysisResult(
      landmarks: emptyLandmarks,
      kneeAngle: 180.0,
      trunkAngle: 0.0,
      ankleAngle: 90.0,
      repetitions: _repetitions,
      stage: _stage,
      depth: 'NOK',
      errors: const [],
      positionScore: 0.0,
      poseDetected: false,
    );
  }

  // ── Construction du résultat complet ──────────────────────────────────────

  PoseAnalysisResult _buildResult(List<PoseLandmarkPoint> landmarks) {
    // Points sagittaux (moyenne gauche/droite pour précision)
    final leftHip = landmarks[PoseLandmarks.leftHip];
    final rightHip = landmarks[PoseLandmarks.rightHip];
    final leftShoulder = landmarks[PoseLandmarks.leftShoulder];
    final rightShoulder = landmarks[PoseLandmarks.rightShoulder];
    final leftKnee = landmarks[PoseLandmarks.leftKnee];
    final rightKnee = landmarks[PoseLandmarks.rightKnee];
    final leftAnkle = landmarks[PoseLandmarks.leftAnkle];
    final rightAnkle = landmarks[PoseLandmarks.rightAnkle];
    final leftFoot = landmarks[PoseLandmarks.leftFootIndex];
    final rightFoot = landmarks[PoseLandmarks.rightFootIndex];

    final shoulder = _avgPoint(leftShoulder, rightShoulder);
    final hip = _avgPoint(leftHip, rightHip);
    final knee = _avgPoint(leftKnee, rightKnee);
    final ankle = _avgPoint(leftAnkle, rightAnkle);
    final foot = _avgPoint(leftFoot, rightFoot);

    // Angles — calculés uniquement si landmarks visibles
    final kneeAngle =
        (hip != null && knee != null && ankle != null && knee.visibility >= 0.5)
            ? _calculateAngle(hip, knee, ankle)
            : 180.0;

    final trunkAngle = (shoulder != null &&
            hip != null &&
            shoulder.visibility >= 0.5 &&
            hip.visibility >= 0.5)
        ? _calculateTrunkAngle(shoulder, hip)
        : 0.0;

    final ankleAngle = (knee != null &&
            ankle != null &&
            foot != null &&
            ankle.visibility >= 0.5)
        ? _calculateAngle(knee, ankle, foot)
        : 90.0;

    // Stage + compteur de répétitions
    final newStage = kneeAngle < _kneeAngleDown ? 'down' : 'up';
    if (_stage == 'down' && newStage == 'up') _repetitions++;
    _stage = newStage;

    // Profondeur
    final depth = kneeAngle <= _depthThreshold ? 'OK' : 'NOK';

    // Erreurs sagittales
    final errors = <String>[];

    // E2 — Décollement talons
    if (ankle != null && foot != null) {
      if (ankle.y - foot.y < -0.03) errors.add('E2_TALON');
    }

    // E1 — Butt wink (trop bas)
    if (newStage == 'down' && kneeAngle < 75) errors.add('E1_BUTT_WINK');

    // E3 — Forward lean (penché trop en avant)
    if (trunkAngle > _trunkErrorThreshold) errors.add('E3_FORWARD_LEAN');

    // E4 — Profondeur insuffisante
    if (newStage == 'down' && depth == 'NOK') errors.add('E4_PROFONDEUR');

    // E5 — Genou > orteil (avance trop)
    if (knee != null && foot != null) {
      if (knee.x - foot.x > 0.05) errors.add('E5_GENOU_ORTEIL');
    }

    // Score position
    final positionScore = _calculatePositionScore(hip, shoulder, ankle);

    // Vérifier si assez de landmarks sont visibles
    final poseDetected = _hasEnoughLandmarks(landmarks);

    return PoseAnalysisResult(
      landmarks: landmarks,
      kneeAngle: kneeAngle,
      trunkAngle: trunkAngle,
      ankleAngle: ankleAngle,
      repetitions: _repetitions,
      stage: _stage,
      depth: depth,
      errors: errors,
      positionScore: positionScore,
      poseDetected: poseDetected,
    );
  }

  /// Vérifier si assez de landmarks clés sont visibles
  bool _hasEnoughLandmarks(List<PoseLandmarkPoint> landmarks) {
    int visibleCount = 0;
    final keyIndices = [
      PoseLandmarks.leftHip,
      PoseLandmarks.rightHip,
      PoseLandmarks.leftKnee,
      PoseLandmarks.rightKnee,
      PoseLandmarks.leftAnkle,
      PoseLandmarks.rightAnkle,
      PoseLandmarks.leftShoulder,
      PoseLandmarks.rightShoulder,
    ];
    for (final idx in keyIndices) {
      if (idx < landmarks.length && landmarks[idx].visibility >= 0.5) {
        visibleCount++;
      }
    }
    return visibleCount >= 6;
  }

  // ── Calculs géométriques ──────────────────────────────────────────────────

  double _calculateAngle(
      PoseLandmarkPoint a, PoseLandmarkPoint b, PoseLandmarkPoint c) {
    final radians =
        math.atan2(c.y - b.y, c.x - b.x) - math.atan2(a.y - b.y, a.x - b.x);
    double angle = radians.abs() * 180 / math.pi;
    if (angle > 180) angle = 360 - angle;
    return angle;
  }

  double _calculateTrunkAngle(
      PoseLandmarkPoint shoulder, PoseLandmarkPoint hip) {
    final dx = hip.x - shoulder.x;
    final dy = hip.y - shoulder.y;
    return math.atan2(dx.abs(), dy.abs()) * 180 / math.pi;
  }

  double _calculatePositionScore(PoseLandmarkPoint? hip,
      PoseLandmarkPoint? shoulder, PoseLandmarkPoint? ankle) {
    if (hip == null) return 0.0;
    const centerX = 0.5;
    final distFromCenter = (hip.x - centerX).abs();
    final centerScore = (1.0 - distFromCenter / 0.25).clamp(0.0, 1.0) * 50;
    final vertScore = (hip.y > 0.2 && hip.y < 0.8) ? 30.0 : 0.0;
    final bodyScore =
        (shoulder != null ? 10.0 : 0.0) + (ankle != null ? 10.0 : 0.0);
    return (centerScore + vertScore + bodyScore).clamp(0.0, 100.0);
  }

  PoseLandmarkPoint? _avgPoint(PoseLandmarkPoint? a, PoseLandmarkPoint? b) {
    if (a == null && b == null) return null;
    if (a == null) return b;
    if (b == null) return a;
    return PoseLandmarkPoint(
      x: (a.x + b.x) / 2,
      y: (a.y + b.y) / 2,
      z: (a.z + b.z) / 2,
      visibility: (a.visibility + b.visibility) / 2,
    );
  }

  // ── Utilitaires ───────────────────────────────────────────────────────────

  void resetCounter() {
    _repetitions = 0;
    _stage = 'up';
  }

  int get repetitions => _repetitions;
  String get stage => _stage;

  Future<void> dispose() async {
    await _poseDetector?.close();
    _poseDetector = null;
    _isInitialized = false;
    _isProcessing = false;
  }
}
