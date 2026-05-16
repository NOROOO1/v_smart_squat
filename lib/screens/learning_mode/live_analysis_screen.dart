import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../services/camera_service.dart';
import '../../services/pose_detection_service.dart';
import '../../services/audio_feedback_service.dart';
import '../../utils/coordinate_mapper.dart';

class LiveAnalysisScreen extends StatefulWidget {
  final int maxReps;
  final String weekRepetitions;

  const LiveAnalysisScreen({
    super.key,
    this.maxReps = 10,
    this.weekRepetitions = '10',
  });

  @override
  State<LiveAnalysisScreen> createState() => _LiveAnalysisScreenState();
}

class _LiveAnalysisScreenState extends State<LiveAnalysisScreen>
    with TickerProviderStateMixin {
  final CameraService _cameraService = CameraService();
  final PoseDetectionService _poseService = PoseDetectionService();
  final AudioFeedbackService _audioService = AudioFeedbackService();

  double _kneeAngle = 180.0;
  double _trunkAngle = 0.0;
  int _repetitions = 0;
  String _stage = 'up';
  String _depth = 'NOK';
  List<String> _errors = [];
  bool _poseDetected = false;
  bool _cameraInitialized = false;
  bool _debugMode = false;

  List<PoseLandmarkPoint> _landmarks = [];

  Timer? _feedbackTimer;
  Timer? _autoStopTimer;
  int _frameTimestamp = 0;

  late AnimationController _repController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _repController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    // ✅ Initialiser avec modèle accurate (précision maximale)
    await _poseService.initialize(model: 'accurate');

    // ✅ Callback: reçoit PoseAnalysisResult COMPLET (landmarks + angles + reps + errors)
    _poseService.onPoseDetected = (result) {
      if (!mounted) return;

      if (!result.poseDetected) {
        setState(() {
          _landmarks = [];
          _poseDetected = false;
        });
        return;
      }

      // ✅ Mettre à jour TOUS les paramètres depuis le résultat
      if (_debugMode) {
        // Print trois premiers landmarks pour debug
        for (int i = 0; i < 3 && i < result.landmarks.length; i++) {
          final lm = result.landmarks[i];
          debugPrint(
              '[DEBUG] lm#$i -> x:${lm.x.toStringAsFixed(3)}, y:${lm.y.toStringAsFixed(3)}, vis:${lm.visibility.toStringAsFixed(2)}');
        }
      }

      setState(() {
        _landmarks = result.landmarks;
        _poseDetected = result.poseDetected;
        _kneeAngle = result.kneeAngle;
        _trunkAngle = result.trunkAngle;
        _repetitions = result.repetitions;
        _stage = result.stage;
        _depth = result.depth;
        _errors = result.errors;
      });
    };

    final success = await _cameraService.initializeCamera();
    if (success) {
      // ✅ CORRECTION: Rotation dynamique depuis sensorOrientation (doc Google ML Kit)
      // La doc recommande d'utiliser camera.sensorOrientation au lieu de hardcoder 270°
      final sensorOrientation = _cameraService.sensorOrientation;
      if (sensorOrientation != null) {
        _poseService.setCameraRotation(sensorOrientation.toDouble());
        debugPrint(
            '[LiveAnalysis] Rotation caméra: ${sensorOrientation}° (depuis sensorOrientation)');
      } else {
        // Fallback: 270° pour caméra arrière Android standard
        _poseService.setCameraRotation(270.0);
      }

      setState(() {
        _cameraInitialized = true;
      });
      _startAnalysis();
    }
  }

  void _startAnalysis() {
    _cameraService.startImageStream((CameraImage image) {
      if (!mounted) return;
      _frameTimestamp++;
      _poseService.processFrame(image, _frameTimestamp);
    });

    // Feedback audio toutes les 3 secondes
    _feedbackTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _speakFeedback();
    });

    // Auto-stop quand maxReps atteint
    _autoStopTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_repetitions >= widget.maxReps) {
        timer.cancel();
        _navigateToSummary();
      }
    });
  }

  void _speakFeedback() {
    if (_errors.isEmpty) {
      if (_stage == 'down') {
        _audioService.speakFeedback('Bien bas');
      } else {
        _audioService.speakFeedback('Montee');
      }
    } else if (_errors.contains('E3_FORWARD_LEAN')) {
      _audioService.speakFeedback('Redressez le dos');
    } else if (_errors.contains('E4_PROFONDEUR')) {
      _audioService.speakFeedback('Descendez plus bas');
    } else if (_errors.contains('E1_BUTT_WINK')) {
      _audioService.speakFeedback('Attention aux lombaires');
    } else if (_errors.contains('E2_TALON')) {
      _audioService.speakFeedback('Gardez les talons au sol');
    } else if (_errors.contains('E5_GENOU_ORTEIL')) {
      _audioService.speakFeedback('Contrôlez la position du genou');
    }
  }

  void _navigateToSummary() {
    _audioService.stop();
    _feedbackTimer?.cancel();
    _autoStopTimer?.cancel();
    _cameraService.stopImageStream();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: const Color(0xFF0F131E),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Session terminée !',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Text(
                  '$_repetitions répétitions',
                  style:
                      const TextStyle(color: Color(0xFF378ADD), fontSize: 32),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF378ADD),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                  ),
                  child: const Text('Retour'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _exitSession() {
    _audioService.stop();
    _feedbackTimer?.cancel();
    _autoStopTimer?.cancel();
    _cameraService.stopImageStream();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _repController.dispose();
    _pulseController.dispose();
    _feedbackTimer?.cancel();
    _autoStopTimer?.cancel();
    _audioService.dispose();
    _cameraService.stopImageStream();
    _cameraService.dispose();
    _poseService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F131E),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildTopBar(),
                Expanded(child: _buildCameraArea()),
              ],
            ),
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                  onTap: _exitSession, child: _buildExitButton()),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _debugMode = !_debugMode;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _debugMode
                        ? const Color(0xFF1D9E75).withOpacity(0.9)
                        : const Color(0xFF313441).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.bug_report,
                    color: _debugMode ? Colors.white : Colors.orangeAccent,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('SESSION EN COURS',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: Color(0xFF1D9E75),
              )),
          Text('$_repetitions/${widget.maxReps}',
              style: const TextStyle(
                fontFamily: 'Lexend',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              )),
        ],
      ),
    );
  }

  Widget _buildExitButton() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF313441).withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE74C3C).withOpacity(0.3)),
      ),
      child: const Icon(Icons.close, color: Color(0xFFE74C3C), size: 24),
    );
  }

  Widget _buildCameraArea() {
    return Stack(
      children: [
        if (_cameraInitialized && _cameraService.controller != null)
          Positioned.fill(child: CameraPreview(_cameraService.controller!)),
        if (_poseDetected &&
            _landmarks.isNotEmpty &&
            _cameraService.controller != null &&
            _cameraService.controller!.value.previewSize != null)
          Positioned.fill(
            child: CustomPaint(
              painter: _SagittalPosePainter(
                landmarks: _landmarks,
                kneeAngle: _kneeAngle,
                trunkAngle: _trunkAngle,
                stage: _stage,
                errors: _errors,
                previewSize: _cameraService.controller!.value.previewSize!,
                isFrontCamera:
                    _cameraService.controller!.description.lensDirection ==
                        CameraLensDirection.front,
                showValues: _debugMode,
              ),
            ),
          ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _buildBottomPanel(),
        ),
      ],
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          _buildRepCounter(),
          const SizedBox(height: 16),
          _buildAnglesDisplay(),
          const SizedBox(height: 16),
          if (_errors.isNotEmpty) _buildErrorList(),
          const SizedBox(height: 16),
          _buildProgressBar(),
        ],
      ),
    );
  }

  Widget _buildRepCounter() {
    return Center(
      child: Column(
        children: [
          Text('REPETITIONS',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: const Color(0xFFC0C7D3).withOpacity(0.7),
              )),
          const SizedBox(height: 4),
          AnimatedBuilder(
            animation: _repController,
            builder: (context, child) {
              return Transform.scale(
                scale: _repController.value,
                child: Text('$_repetitions',
                    style: TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: _stage == 'down'
                          ? const Color(0xFF378ADD)
                          : const Color(0xFFFFFFFF),
                    )),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(_stage == 'down' ? 'DESCENTE' : 'MONTEE',
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _stage == 'down'
                    ? const Color(0xFF378ADD)
                    : const Color(0xFF1D9E75),
              )),
        ],
      ),
    );
  }

  Widget _buildAnglesDisplay() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildAngleCard(
            'GENOU',
            '${_kneeAngle.toInt()} deg',
            _kneeAngle <= 90
                ? const Color(0xFF1D9E75)
                : const Color(0xFFFFFFFF)),
        _buildAngleCard(
            'TRONC',
            '${_trunkAngle.toInt()} deg',
            _trunkAngle <= 30
                ? const Color(0xFF1D9E75)
                : const Color(0xFFFFD580)),
        _buildAngleCard('PROF.', _depth,
            _depth == 'OK' ? const Color(0xFF1D9E75) : const Color(0xFFE74C3C)),
      ],
    );
  }

  Widget _buildAngleCard(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF171B27).withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF313441).withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: const Color(0xFFC0C7D3).withOpacity(0.7),
              )),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                fontFamily: 'Lexend',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: valueColor,
              )),
        ],
      ),
    );
  }

  Widget _buildErrorList() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1F00).withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCF7E11).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFFCF7E11), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_errors.join('  '),
                style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFFFD580),
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('PROGRESSION',
                style: TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFC0C7D3).withOpacity(0.7),
                )),
            Text('${((_repetitions / widget.maxReps * 100)).toInt()}%',
                style: const TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1D9E75),
                )),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _repetitions / widget.maxReps,
            minHeight: 6,
            backgroundColor: const Color(0xFF313441),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1D9E75)),
          ),
        ),
      ],
    );
  }
}

class _SagittalPosePainter extends CustomPainter {
  final List<PoseLandmarkPoint> landmarks;
  final double kneeAngle;
  final double trunkAngle;
  final String stage;
  final List<String> errors;
  final Size previewSize;
  final bool isFrontCamera;
  final bool showValues;

  _SagittalPosePainter({
    required this.landmarks,
    required this.kneeAngle,
    required this.trunkAngle,
    required this.stage,
    required this.errors,
    required this.previewSize,
    required this.isFrontCamera,
    required this.showValues,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.isEmpty) return;

    final highlightColor = errors.isNotEmpty
        ? const Color(0xFFCF7E11)
        : stage == 'down'
            ? const Color(0xFF378ADD)
            : const Color(0xFF1D9E75);

    final bonePaint = Paint()
      ..color = highlightColor.withOpacity(0.7)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final jointPaint = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = highlightColor.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Skeleton connections using MediaPipe indices
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.nose,
        PoseLandmarks.leftShoulder);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.nose,
        PoseLandmarks.rightShoulder);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.leftShoulder,
        PoseLandmarks.rightShoulder);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.leftShoulder,
        PoseLandmarks.leftHip);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.rightShoulder,
        PoseLandmarks.rightHip);
    _drawBoneByIndex(
        canvas, size, bonePaint, PoseLandmarks.leftHip, PoseLandmarks.rightHip);
    _drawBoneByIndex(
        canvas, size, bonePaint, PoseLandmarks.leftHip, PoseLandmarks.leftKnee);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.rightHip,
        PoseLandmarks.rightKnee);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.leftKnee,
        PoseLandmarks.leftAnkle);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.rightKnee,
        PoseLandmarks.rightAnkle);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.leftAnkle,
        PoseLandmarks.leftFootIndex);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.rightAnkle,
        PoseLandmarks.rightFootIndex);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.leftShoulder,
        PoseLandmarks.leftElbow);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.rightShoulder,
        PoseLandmarks.rightElbow);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.leftElbow,
        PoseLandmarks.leftWrist);
    _drawBoneByIndex(canvas, size, bonePaint, PoseLandmarks.rightElbow,
        PoseLandmarks.rightWrist);

    // Key sagittal points
    final sagittalPoints = <int, double>{
      PoseLandmarks.nose: 5.0,
      PoseLandmarks.leftShoulder: 7.0,
      PoseLandmarks.rightShoulder: 7.0,
      PoseLandmarks.leftHip: 8.0,
      PoseLandmarks.rightHip: 8.0,
      PoseLandmarks.leftKnee: 8.0,
      PoseLandmarks.rightKnee: 8.0,
      PoseLandmarks.leftAnkle: 7.0,
      PoseLandmarks.rightAnkle: 7.0,
      PoseLandmarks.leftFootIndex: 5.0,
      PoseLandmarks.rightFootIndex: 5.0,
      PoseLandmarks.leftElbow: 5.0,
      PoseLandmarks.rightElbow: 5.0,
      PoseLandmarks.leftWrist: 4.0,
      PoseLandmarks.rightWrist: 4.0,
    };

    for (final entry in sagittalPoints.entries) {
      if (entry.key >= landmarks.length) continue;
      final lm = landmarks[entry.key];
      if (lm.visibility < 0.4) continue;
      final offset =
          landmarkToOffset(lm.x, lm.y, size, previewSize, isFrontCamera);
      final radius = entry.value;
      canvas.drawCircle(offset, radius + 4, ringPaint);
      canvas.drawCircle(offset, radius, jointPaint);
      if (showValues) {
        final txt =
            'x:${lm.x.toStringAsFixed(3)} y:${lm.y.toStringAsFixed(3)} z:${lm.z.toStringAsFixed(2)}';
        final tp = TextPainter(
          text: TextSpan(
            text: txt,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        tp.layout();
        tp.paint(
            canvas, Offset(offset.dx + radius + 6, offset.dy - tp.height / 2));
      }
    }

    // Knee angle display
    final leftKnee = PoseLandmarks.leftKnee < landmarks.length
        ? landmarks[PoseLandmarks.leftKnee]
        : null;
    final rightKnee = PoseLandmarks.rightKnee < landmarks.length
        ? landmarks[PoseLandmarks.rightKnee]
        : null;
    final kneePoint = leftKnee ?? rightKnee;

    if (kneePoint != null) {
      final kneeOffset = landmarkToOffset(
          kneePoint.x, kneePoint.y, size, previewSize, isFrontCamera);
      final kx = kneeOffset.dx;
      final ky = kneeOffset.dy;
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${kneeAngle.toInt()} deg',
          style: TextStyle(
            color: kneeAngle <= 90
                ? const Color(0xFF1D9E75)
                : const Color(0xFFFFFFFF),
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(kx + 10, ky - 8));
    }
  }

  void _drawBoneByIndex(
      Canvas canvas, Size size, Paint paint, int idxA, int idxB) {
    if (idxA >= landmarks.length || idxB >= landmarks.length) return;
    final a = landmarks[idxA];
    final b = landmarks[idxB];
    if (a.visibility < 0.4 || b.visibility < 0.4) return;
    final oa = landmarkToOffset(a.x, a.y, size, previewSize, isFrontCamera);
    final ob = landmarkToOffset(b.x, b.y, size, previewSize, isFrontCamera);
    canvas.drawLine(oa, ob, paint);
  }

  @override
  bool shouldRepaint(_SagittalPosePainter oldDelegate) =>
      oldDelegate.landmarks != landmarks ||
      oldDelegate.kneeAngle != kneeAngle ||
      oldDelegate.trunkAngle != trunkAngle ||
      oldDelegate.stage != stage ||
      oldDelegate.errors != errors ||
      oldDelegate.previewSize != previewSize ||
      oldDelegate.isFrontCamera != isFrontCamera ||
      oldDelegate.showValues != showValues;
}
