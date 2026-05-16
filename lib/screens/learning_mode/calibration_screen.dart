import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../services/camera_service.dart';
import '../../services/pose_detection_service.dart';
import '../../services/audio_feedback_service.dart';
import 'live_analysis_screen.dart';
import 'dart:async';

/// Enum pour l'état de positionnement de la personne
enum PositionStatus {
  noPerson,
  tooLeft,
  tooRight,
  tooClose,
  tooFar,
  centered,
}

class CalibrationScreen extends StatefulWidget {
  final int maxReps;
  final String weekRepetitions;

  const CalibrationScreen({
    super.key,
    this.maxReps = 10,
    this.weekRepetitions = '10',
  });

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen>
    with TickerProviderStateMixin {
  final CameraService _cameraService = CameraService();
  final PoseDetectionService _poseService = PoseDetectionService();
  final AudioFeedbackService _audioService = AudioFeedbackService();

  double _positionScore = 0.0;
  bool _isLoading = true;
  bool _cameraInitialized = false;
  PositionStatus _positionStatus = PositionStatus.noPerson;

  // ✅ MediaPipe → List indexée (pas Map avec strings)
  List<PoseLandmarkPoint>? _landmarks;

  Timer? _autoTransitionTimer;
  Timer? _feedbackTimer;
  int _frameTimestamp = 0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    // ✅ Initialiser MLKit PoseDetector
    await _poseService.initialize();

    // ✅ Callback: reçoit PoseAnalysisResult COMPLET (landmarks + angles + errors)
    _poseService.onPoseDetected = (result) {
      if (!mounted) return;
      // Extraire les landmarks du résultat complet
      _updatePositionFromLandmarks(result.landmarks);
    };

    final success = await _cameraService.initializeCamera();
    if (success) {
      // ✅ CORRECTION: Rotation dynamique depuis sensorOrientation (doc Google ML Kit)
      // La doc recommande d'utiliser camera.sensorOrientation au lieu de hardcoder 270°
      final sensorOrientation = _cameraService.sensorOrientation;
      if (sensorOrientation != null) {
        _poseService.setCameraRotation(sensorOrientation.toDouble());
        debugPrint(
            '[Calibration] Rotation caméra: ${sensorOrientation}° (depuis sensorOrientation)');
      } else {
        // Fallback: 270° pour caméra arrière Android standard
        _poseService.setCameraRotation(270.0);
      }

      setState(() {
        _cameraInitialized = true;
        _isLoading = false;
      });
      _startPositionDetection();
    } else {
      setState(() => _isLoading = false);
      _showPermissionDialog();
    }
  }

  /// ✅ Stream caméra → MLKit (NV21 requis par MediaPipe Android)
  void _startPositionDetection() {
    _feedbackTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _speakPositionFeedback();
    });

    _cameraService.startImageStream((CameraImage image) {
      if (!mounted) return;
      _frameTimestamp++;
      // ✅ Envoyer directement au service — pas d'InputImage MLKit
      _poseService.processFrame(image, _frameTimestamp);
    });
  }

  /// ✅ Utilise les indices MediaPipe (PoseLandmarks.leftHip = 23, etc.)
  void _updatePositionFromLandmarks(List<PoseLandmarkPoint>? landmarks) {
    if (landmarks == null || landmarks.isEmpty) {
      if (mounted) {
        setState(() {
          _landmarks = null;
          _positionStatus = PositionStatus.noPerson;
          _positionScore = 0.0;
        });
      }
      return;
    }

    // ✅ Accès par index MediaPipe — plus de Map avec strings
    final leftHip = landmarks[PoseLandmarks.leftHip];
    final rightHip = landmarks[PoseLandmarks.rightHip];
    final leftShoulder = landmarks[PoseLandmarks.leftShoulder];
    final rightShoulder = landmarks[PoseLandmarks.rightShoulder];
    final leftAnkle = landmarks[PoseLandmarks.leftAnkle];
    final rightAnkle = landmarks[PoseLandmarks.rightAnkle];

    // Visibilité minimale pour considérer un landmark valide
    const double minVisibility = 0.5;

    // Hanche moyenne (point de centrage)
    PoseLandmarkPoint? hip;
    if (leftHip.visibility >= minVisibility &&
        rightHip.visibility >= minVisibility) {
      hip = PoseLandmarkPoint(
        x: (leftHip.x + rightHip.x) / 2,
        y: (leftHip.y + rightHip.y) / 2,
        z: (leftHip.z + rightHip.z) / 2,
        visibility: (leftHip.visibility + rightHip.visibility) / 2,
      );
    } else if (leftHip.visibility >= minVisibility) {
      hip = leftHip;
    } else if (rightHip.visibility >= minVisibility) {
      hip = rightHip;
    }

    if (hip == null) {
      if (mounted) {
        setState(() {
          _landmarks = landmarks;
          _positionStatus = PositionStatus.noPerson;
          _positionScore = 0.0;
        });
      }
      return;
    }

    // Épaule moyenne pour estimer la taille du corps
    double shoulderY = -1;
    if (leftShoulder.visibility >= minVisibility ||
        rightShoulder.visibility >= minVisibility) {
      shoulderY = leftShoulder.visibility >= minVisibility
          ? leftShoulder.y
          : rightShoulder.y;
    }

    // Cheville moyenne
    double ankleY = -1;
    if (leftAnkle.visibility >= minVisibility ||
        rightAnkle.visibility >= minVisibility) {
      ankleY =
          leftAnkle.visibility >= minVisibility ? leftAnkle.y : rightAnkle.y;
    }

    // Taille du corps normalisée (0.0–1.0)
    double bodySize = 0.0;
    if (shoulderY >= 0 && ankleY >= 0) {
      bodySize = (ankleY - shoulderY).abs();
    }

    const double centerMin = 0.35;
    const double centerMax = 0.65;

    PositionStatus newStatus;
    double newScore;

    if (bodySize > 0 && bodySize < 0.25) {
      newStatus = PositionStatus.tooFar;
      newScore = (_positionScore - 2).clamp(0.0, 100.0);
    } else if (bodySize > 0.95) {
      newStatus = PositionStatus.tooClose;
      newScore = (_positionScore - 2).clamp(0.0, 100.0);
    } else if (hip.x < centerMin) {
      newStatus = PositionStatus.tooLeft;
      newScore = (_positionScore - 1).clamp(0.0, 100.0);
    } else if (hip.x > centerMax) {
      newStatus = PositionStatus.tooRight;
      newScore = (_positionScore - 1).clamp(0.0, 100.0);
    } else {
      newStatus = PositionStatus.centered;

      // Score basé sur précision du centrage
      final distanceFromCenter = (hip.x - 0.5).abs();
      final centerScore = (1.0 - distanceFromCenter / 0.15) * 60;

      // Score basé sur visibilité des landmarks clés
      final keyVisibilities = [
        leftHip.visibility,
        rightHip.visibility,
        leftShoulder.visibility,
        rightShoulder.visibility,
        landmarks[PoseLandmarks.leftKnee].visibility,
        landmarks[PoseLandmarks.rightKnee].visibility,
        leftAnkle.visibility,
        rightAnkle.visibility,
      ];
      final avgVisibility =
          keyVisibilities.reduce((a, b) => a + b) / keyVisibilities.length;
      final bodyScore = avgVisibility * 40;

      final targetScore = (centerScore + bodyScore).clamp(0.0, 100.0);

      newScore = _positionScore < targetScore
          ? (_positionScore + 3).clamp(0.0, targetScore)
          : (_positionScore - 1).clamp(targetScore, 100.0);
    }

    if (mounted) {
      setState(() {
        _landmarks = landmarks;
        _positionStatus = newStatus;
        _positionScore = newScore;
      });
    }

    if (_positionScore >= 80 && _autoTransitionTimer == null) {
      _startAutoTransition();
    } else if (_positionScore < 80) {
      _autoTransitionTimer?.cancel();
      _autoTransitionTimer = null;
    }
  }

  void _speakPositionFeedback() {
    switch (_positionStatus) {
      case PositionStatus.noPerson:
        break;
      case PositionStatus.tooLeft:
      case PositionStatus.tooRight:
        _audioService.speakPositioningFeedback(20);
        break;
      case PositionStatus.tooClose:
      case PositionStatus.tooFar:
        _audioService.speakPositioningFeedback(30);
        break;
      case PositionStatus.centered:
        _audioService.speakPositioningFeedback(
            _positionScore >= 80 ? 90 : _positionScore);
        break;
    }
  }

  void _startAutoTransition() {
    _autoTransitionTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _positionScore >= 80) _navigateToAnalysis();
    });
  }

  void _navigateToAnalysis() {
    _audioService.stop();
    _feedbackTimer?.cancel();
    _autoTransitionTimer?.cancel();
    _cameraService.stopImageStream();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LiveAnalysisScreen(
          maxReps: widget.maxReps,
          weekRepetitions: widget.weekRepetitions,
        ),
      ),
    );
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF262A36),
        title: const Text('Permission Caméra Requise',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'L\'application a besoin d\'accéder à la caméra pour analyser votre position.',
          style: TextStyle(color: Color(0xFFDFE2F2)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _initializeServices();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF378ADD)),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _autoTransitionTimer?.cancel();
    _pulseController.dispose();
    _audioService.dispose();
    _cameraService.stopImageStream();
    _cameraService.dispose();
    _poseService.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F131E),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildTopAppBar(),
                Expanded(
                  child: _isLoading
                      ? _buildLoadingView()
                      : _cameraInitialized
                          ? _buildCameraView()
                          : _buildErrorView(),
                ),
              ],
            ),
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: _navigateToAnalysis,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF313441).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF378ADD).withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(Icons.arrow_upward,
                      color: Color(0xFF378ADD), size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(Icons.arrow_back,
                    color: Color(0xFF378ADD), size: 24),
              ),
              const SizedBox(width: 16),
              const Text('CALIBRATION',
                  style: TextStyle(
                    fontFamily: 'Lexend',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    letterSpacing: 2,
                    color: Color(0xFF378ADD),
                  )),
            ],
          ),
          const Text('SQUATANALYSE',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1,
                color: Colors.white,
              )),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF378ADD)),
          SizedBox(height: 24),
          Text('Initialisation caméra + détection...',
              style: TextStyle(color: Color(0xFFDFE2F2), fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt_outlined,
                size: 80, color: Color(0xFF8c919c)),
            const SizedBox(height: 24),
            const Text('Impossible d\'accéder à la caméra',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            const Text(
                'Veuillez autoriser l\'accès à la caméra dans les paramètres.',
                style: TextStyle(color: Color(0xFFDFE2F2), fontSize: 14),
                textAlign: TextAlign.center),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _initializeServices,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF378ADD),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraView() {
    return Stack(
      children: [
        Positioned.fill(
          child: _cameraService.controller != null
              ? CameraPreview(_cameraService.controller!)
              : Container(color: Colors.black),
        ),

        // ✅ Painter MediaPipe — List<PoseLandmarkPoint> avec indices
        Positioned.fill(
          child: CustomPaint(
            painter: _CalibrationLandmarksPainter(
              landmarks: _landmarks,
              status: _positionStatus,
              score: _positionScore,
            ),
          ),
        ),

        Positioned(
          top: 16,
          left: 0,
          right: 60,
          child: Center(child: _buildStatusBadge()),
        ),
        Positioned(
          top: 70,
          left: 0,
          right: 0,
          child: Center(child: _buildPositionScoreDisplay()),
        ),
        if (_positionStatus != PositionStatus.noPerson &&
            _positionStatus != PositionStatus.centered)
          Positioned.fill(child: _buildDirectionFeedback()),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _buildBottomPanel(),
        ),
        ..._buildCornerAccents(),
      ],
    );
  }

  Widget _buildStatusBadge() {
    final config = _getStatusConfig();
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _positionStatus == PositionStatus.noPerson
              ? _pulseAnimation.value
              : 1.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: config.bgColor.withOpacity(0.92),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: config.borderColor.withOpacity(0.4), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(config.icon, color: config.iconColor, size: 16),
                const SizedBox(width: 8),
                Text(config.message,
                    style: TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: config.textColor,
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPositionScoreDisplay() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F131E).withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _positionStatus == PositionStatus.noPerson
              ? const Color(0xFF414751).withOpacity(0.4)
              : _positionScore >= 80
                  ? const Color(0xFF1D9E75).withOpacity(0.5)
                  : const Color(0xFF378ADD).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('POSITION',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: const Color(0xFFC0C7D3).withOpacity(0.7),
              )),
          const SizedBox(width: 12),
          Text(
            _positionStatus == PositionStatus.noPerson
                ? '0'
                : '${_positionScore.toInt()}',
            style: TextStyle(
              fontFamily: 'Lexend',
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: _positionStatus == PositionStatus.noPerson
                  ? const Color(0xFF8c919c)
                  : _positionScore >= 80
                      ? const Color(0xFF1D9E75)
                      : const Color(0xFF378ADD),
            ),
          ),
          Text('%',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _positionStatus == PositionStatus.noPerson
                    ? const Color(0xFF8c919c)
                    : const Color(0xFF378ADD),
              )),
        ],
      ),
    );
  }

  Widget _buildDirectionFeedback() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Stack(
            children: [
              if (_positionStatus == PositionStatus.tooLeft)
                Positioned(
                  left: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Opacity(
                      opacity: _pulseAnimation.value,
                      child: _buildDirectionChip(
                          icon: Icons.arrow_back, label: 'DROITE'),
                    ),
                  ),
                ),
              if (_positionStatus == PositionStatus.tooRight)
                Positioned(
                  right: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Opacity(
                      opacity: _pulseAnimation.value,
                      child: _buildDirectionChip(
                          icon: Icons.arrow_forward, label: 'GAUCHE'),
                    ),
                  ),
                ),
              if (_positionStatus == PositionStatus.tooClose)
                Positioned(
                  bottom: 200,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Opacity(
                      opacity: _pulseAnimation.value,
                      child: _buildDirectionChipH(
                          icon: Icons.zoom_out, label: 'RECULEZ'),
                    ),
                  ),
                ),
              if (_positionStatus == PositionStatus.tooFar)
                Positioned(
                  bottom: 200,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Opacity(
                      opacity: _pulseAnimation.value,
                      child: _buildDirectionChipH(
                          icon: Icons.zoom_in, label: 'AVANCEZ'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDirectionChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFCF7E11).withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                fontFamily: 'Lexend',
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1,
              )),
        ],
      ),
    );
  }

  Widget _buildDirectionChipH({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFCF7E11).withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(
                fontFamily: 'Lexend',
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.5,
              )),
        ],
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFF0F131E),
            const Color(0xFF0F131E).withOpacity(0.95),
            const Color(0xFF0F131E).withOpacity(0.0),
          ],
          stops: const [0.0, 0.7, 1.0],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('ANALYSE DE POSITION',
                  style: TextStyle(
                    fontFamily: 'Lexend',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC0C7D3),
                    letterSpacing: 1.5,
                  )),
              Text(
                _positionStatus == PositionStatus.noPerson
                    ? 'En attente...'
                    : _positionScore >= 80
                        ? '✓ Prêt'
                        : 'Ajustez votre position',
                style: TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: _positionScore >= 80
                      ? const Color(0xFF1D9E75)
                      : const Color(0xFFCF7E11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _positionStatus == PositionStatus.noPerson
                  ? 0.0
                  : _positionScore / 100,
              minHeight: 6,
              backgroundColor: const Color(0xFF313441),
              valueColor: AlwaysStoppedAnimation<Color>(
                _positionScore >= 80
                    ? const Color(0xFF1D9E75)
                    : const Color(0xFF4494E7),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF171B27).withOpacity(0.95),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: _getStatusConfig().borderColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getStatusConfig().iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(_getStatusConfig().icon,
                      color: _getStatusConfig().iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(_getInstructionText(),
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFFDFE2F2), height: 1.4)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _positionScore >= 80 ? _navigateToAnalysis : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _positionScore >= 80
                    ? const Color(0xFF1D9E75)
                    : const Color(0xFF313441),
                foregroundColor: _positionScore >= 80
                    ? Colors.white
                    : const Color(0xFF8c919c),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _positionScore >= 80
                        ? 'COMMENCER L\'ANALYSE'
                        : 'POSITIONNEZ-VOUS',
                    style: const TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    _positionScore >= 80
                        ? Icons.check_circle
                        : Icons.person_search,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCornerAccents() {
    const color = Color(0xFF378ADD);
    const sz = 20.0;
    const th = 2.0;
    const top = 80.0;
    const bottom = 260.0;
    return [
      Positioned(
          top: top,
          left: 16,
          child: Container(
              width: sz,
              height: sz,
              decoration: const BoxDecoration(
                  border: Border(
                      top: BorderSide(color: color, width: th),
                      left: BorderSide(color: color, width: th))))),
      Positioned(
          top: top,
          right: 16,
          child: Container(
              width: sz,
              height: sz,
              decoration: const BoxDecoration(
                  border: Border(
                      top: BorderSide(color: color, width: th),
                      right: BorderSide(color: color, width: th))))),
      Positioned(
          bottom: bottom,
          left: 16,
          child: Container(
              width: sz,
              height: sz,
              decoration: const BoxDecoration(
                  border: Border(
                      bottom: BorderSide(color: color, width: th),
                      left: BorderSide(color: color, width: th))))),
      Positioned(
          bottom: bottom,
          right: 16,
          child: Container(
              width: sz,
              height: sz,
              decoration: const BoxDecoration(
                  border: Border(
                      bottom: BorderSide(color: color, width: th),
                      right: BorderSide(color: color, width: th))))),
    ];
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────────────────

  _StatusConfig _getStatusConfig() {
    switch (_positionStatus) {
      case PositionStatus.noPerson:
        return _StatusConfig(
          message: 'AUCUNE PERSONNE DÉTECTÉE',
          icon: Icons.person_off_outlined,
          iconColor: const Color(0xFF8c919c),
          textColor: const Color(0xFFDFE2F2),
          bgColor: const Color(0xFF313441),
          borderColor: const Color(0xFF414751),
        );
      case PositionStatus.tooLeft:
        return _StatusConfig(
          message: 'DÉPLACEZ-VOUS VERS LA DROITE →',
          icon: Icons.arrow_forward,
          iconColor: const Color(0xFFCF7E11),
          textColor: const Color(0xFFFFD580),
          bgColor: const Color(0xFF2A1F00),
          borderColor: const Color(0xFFCF7E11),
        );
      case PositionStatus.tooRight:
        return _StatusConfig(
          message: '← DÉPLACEZ-VOUS VERS LA GAUCHE',
          icon: Icons.arrow_back,
          iconColor: const Color(0xFFCF7E11),
          textColor: const Color(0xFFFFD580),
          bgColor: const Color(0xFF2A1F00),
          borderColor: const Color(0xFFCF7E11),
        );
      case PositionStatus.tooClose:
        return _StatusConfig(
          message: 'RECULEZ DE LA CAMÉRA',
          icon: Icons.zoom_out,
          iconColor: const Color(0xFFCF7E11),
          textColor: const Color(0xFFFFD580),
          bgColor: const Color(0xFF2A1F00),
          borderColor: const Color(0xFFCF7E11),
        );
      case PositionStatus.tooFar:
        return _StatusConfig(
          message: 'AVANCEZ VERS LA CAMÉRA',
          icon: Icons.zoom_in,
          iconColor: const Color(0xFFCF7E11),
          textColor: const Color(0xFFFFD580),
          bgColor: const Color(0xFF2A1F00),
          borderColor: const Color(0xFFCF7E11),
        );
      case PositionStatus.centered:
        return _StatusConfig(
          message: _positionScore >= 80
              ? '✓ POSITION PARFAITE'
              : 'BONNE DIRECTION, CONTINUEZ',
          icon: _positionScore >= 80
              ? Icons.check_circle_outline
              : Icons.person_pin_circle,
          iconColor: _positionScore >= 80
              ? const Color(0xFF1D9E75)
              : const Color(0xFF378ADD),
          textColor: _positionScore >= 80
              ? const Color(0xFF86EFAC)
              : const Color(0xFFDFE2F2),
          bgColor: _positionScore >= 80
              ? const Color(0xFF0f3322)
              : const Color(0xFF313441),
          borderColor: _positionScore >= 80
              ? const Color(0xFF1D9E75)
              : const Color(0xFF378ADD),
        );
    }
  }

  String _getInstructionText() {
    switch (_positionStatus) {
      case PositionStatus.noPerson:
        return 'Placez-vous de profil devant la caméra (vue sagittale). Assurez-vous que votre corps entier est visible.';
      case PositionStatus.tooLeft:
        return 'Votre hanche est détectée trop à gauche. Déplacez-vous vers la droite pour vous centrer.';
      case PositionStatus.tooRight:
        return 'Votre hanche est détectée trop à droite. Déplacez-vous vers la gauche pour vous centrer.';
      case PositionStatus.tooClose:
        return 'Vous êtes trop proche de la caméra. Reculez jusqu\'à ce que votre corps entier soit visible.';
      case PositionStatus.tooFar:
        return 'Vous êtes trop loin de la caméra. Avancez pour que les landmarks soient bien détectés.';
      case PositionStatus.centered:
        return _positionScore >= 80
            ? 'Excellent ! Position parfaite. La session va démarrer automatiquement.'
            : 'Bonne position ! Restez immobile quelques secondes pour valider.';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAINTER — MediaPipe List<PoseLandmarkPoint> avec indices
// ─────────────────────────────────────────────────────────────────────────────

class _CalibrationLandmarksPainter extends CustomPainter {
  // ✅ List (indices MediaPipe) au lieu de Map (strings MLKit)
  final List<PoseLandmarkPoint>? landmarks;
  final PositionStatus status;
  final double score;

  _CalibrationLandmarksPainter({
    required this.landmarks,
    required this.status,
    required this.score,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks == null || landmarks!.isEmpty) return;

    final isGood = status == PositionStatus.centered && score >= 80;
    final dotColor = isGood ? const Color(0xFF1D9E75) : const Color(0xFF378ADD);
    final lineColor =
        isGood ? const Color(0xFF1D9E75) : const Color(0xFF4494E7);

    final dotPaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = lineColor.withOpacity(0.7)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final ringPaint = Paint()
      ..color = dotColor.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // ✅ Connexions par index MediaPipe
    final sagittalConnections = [
      [PoseLandmarks.leftShoulder, PoseLandmarks.leftHip],
      [PoseLandmarks.rightShoulder, PoseLandmarks.rightHip],
      [PoseLandmarks.leftHip, PoseLandmarks.leftKnee],
      [PoseLandmarks.rightHip, PoseLandmarks.rightKnee],
      [PoseLandmarks.leftKnee, PoseLandmarks.leftAnkle],
      [PoseLandmarks.rightKnee, PoseLandmarks.rightAnkle],
      [PoseLandmarks.leftAnkle, PoseLandmarks.leftFootIndex],
      [PoseLandmarks.rightAnkle, PoseLandmarks.rightFootIndex],
      [PoseLandmarks.leftShoulder, PoseLandmarks.rightShoulder],
      [PoseLandmarks.leftHip, PoseLandmarks.rightHip],
      [PoseLandmarks.nose, PoseLandmarks.leftShoulder],
      [PoseLandmarks.nose, PoseLandmarks.rightShoulder],
    ];

    for (final conn in sagittalConnections) {
      _drawConnection(canvas, size, linePaint, conn[0], conn[1]);
    }

    // ✅ Points clés par index MediaPipe
    final keyIndices = [
      PoseLandmarks.nose,
      PoseLandmarks.leftShoulder,
      PoseLandmarks.rightShoulder,
      PoseLandmarks.leftHip,
      PoseLandmarks.rightHip,
      PoseLandmarks.leftKnee,
      PoseLandmarks.rightKnee,
      PoseLandmarks.leftAnkle,
      PoseLandmarks.rightAnkle,
      PoseLandmarks.leftFootIndex,
      PoseLandmarks.rightFootIndex,
    ];

    for (final idx in keyIndices) {
      if (idx >= landmarks!.length) continue;
      final lm = landmarks![idx];
      if (lm.visibility < 0.4) continue; // ignorer landmarks peu visibles

      final offset = Offset(lm.x * size.width, lm.y * size.height);
      canvas.drawCircle(offset, 10, ringPaint);
      canvas.drawCircle(offset, 5, dotPaint);
    }

    // Zone centrale de guidage
    final leftBound = size.width * 0.35;
    final rightBound = size.width * 0.65;

    canvas.drawRect(
      Rect.fromLTRB(
          leftBound, size.height * 0.05, rightBound, size.height * 0.95),
      Paint()
        ..color = isGood
            ? const Color(0xFF1D9E75).withOpacity(0.08)
            : const Color(0xFF378ADD).withOpacity(0.05)
        ..style = PaintingStyle.fill,
    );

    final borderPaint = Paint()
      ..color = isGood
          ? const Color(0xFF1D9E75).withOpacity(0.3)
          : const Color(0xFF378ADD).withOpacity(0.2)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(leftBound, size.height * 0.05),
        Offset(leftBound, size.height * 0.95), borderPaint);
    canvas.drawLine(Offset(rightBound, size.height * 0.05),
        Offset(rightBound, size.height * 0.95), borderPaint);
  }

  // ✅ Accès par index au lieu de Map lookup par string
  void _drawConnection(
      Canvas canvas, Size size, Paint paint, int idxA, int idxB) {
    if (idxA >= landmarks!.length || idxB >= landmarks!.length) return;
    final a = landmarks![idxA];
    final b = landmarks![idxB];
    if (a.visibility < 0.4 || b.visibility < 0.4) return;

    canvas.drawLine(
      Offset(a.x * size.width, a.y * size.height),
      Offset(b.x * size.width, b.y * size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CalibrationLandmarksPainter old) =>
      old.landmarks != landmarks || old.status != status || old.score != score;
}

// ─────────────────────────────────────────────────────────────────────────────
// DATA CLASS
// ─────────────────────────────────────────────────────────────────────────────

class _StatusConfig {
  final String message;
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final Color bgColor;
  final Color borderColor;

  const _StatusConfig({
    required this.message,
    required this.icon,
    required this.iconColor,
    required this.textColor,
    required this.bgColor,
    required this.borderColor,
  });
}
