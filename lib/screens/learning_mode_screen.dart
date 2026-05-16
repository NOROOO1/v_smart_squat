import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/week_program.dart';
import '../services/learning_service.dart';
import 'learning_mode/calibration_screen.dart';

class LearningModeScreen extends StatefulWidget {
  final int currentWeek;

  const LearningModeScreen({
    super.key,
    this.currentWeek = 1,
  });

  @override
  State<LearningModeScreen> createState() => _LearningModeScreenState();
}

class _LearningModeScreenState extends State<LearningModeScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final LearningService _learningService = LearningService();

  late WeekProgram _currentProgram;
  late List<WeekProgram> _allPrograms;
  late List<String> _editableObjectives;
  double _currentTET = 0.0; // Première séance = 0%, ensuite calculé
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _allPrograms = WeekProgram.getCognitiveStageProgram();
    _currentProgram = _allPrograms[widget.currentWeek - 1];
    _editableObjectives = List.from(_currentProgram.objectives);
    _loadTETData();
  }

  Future<void> _loadTETData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final latestTET = await _learningService.getLatestTET(user.id);
      setState(() {
        _currentTET = latestTET;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F131E),
      body: SafeArea(
        child: Column(
          children: [
            // TopAppBar
            _buildTopAppBar(),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Objectifs de la semaine
                    _buildSectionTitle(
                        'Objectif de la semaine ${_currentProgram.weekNumber}'),
                    const SizedBox(height: 16),
                    _buildObjectivesSection(),

                    const SizedBox(height: 32),

                    // Section 2: Paramètres de Session
                    _buildSectionTitle('Paramètres de Session'),
                    const SizedBox(height: 16),
                    _buildSessionParameters(),

                    const SizedBox(height: 32),

                    // Section 3: Charge de travail
                    _buildWorkloadSection(),

                    const SizedBox(height: 32),

                    // Section 4: Seuil de réussite
                    _buildSuccessThreshold(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // CTA Button
      bottomNavigationBar: _buildCTAButton(),
    );
  }

  Widget _buildTopAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0F131E),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(
                  Icons.arrow_back,
                  color: Color(0xFF378ADD),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'MODE APPRENTISSAGE',
                style: TextStyle(
                  fontFamily: 'Lexend',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: 0.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0f3322),
                border: Border.all(
                  color: const Color(0xFF1D9E75).withOpacity(0.3),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'SEMAINE ${_currentProgram.weekNumber}/${_currentProgram.totalWeeks}',
                style: const TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1D9E75),
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Lexend',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Color(0xFFC0C7D3),
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildObjectivesSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF262A36),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          ..._editableObjectives.asMap().entries.map((entry) {
            final index = entry.key;
            final objective = entry.value;
            final isCompleted = index < 2; // Exemple: 2 premiers complétés

            return Padding(
              padding: EdgeInsets.only(
                  bottom: index < _editableObjectives.length - 1 ? 16 : 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      // Toggle completion status
                      setState(() {
                        // TODO: Implement completion toggle
                      });
                    },
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted
                            ? const Color(0xFF1D9E75).withOpacity(0.2)
                            : Colors.transparent,
                        border: Border.all(
                          color: isCompleted
                              ? const Color(0xFF1D9E75).withOpacity(0.4)
                              : const Color(0xFF414751),
                          width: 1.5,
                        ),
                      ),
                      child: isCompleted
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Color(0xFF1D9E75),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onLongPress: () => _editObjective(index),
                      child: Text(
                        objective,
                        style: TextStyle(
                          color: const Color(0xFFDFE2F2),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          decoration:
                              isCompleted ? TextDecoration.lineThrough : null,
                          decorationColor: const Color(0xFF1D9E75),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.edit,
                      size: 16,
                      color: Color(0xFF8c919c),
                    ),
                    onPressed: () => _editObjective(index),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Future<void> _editObjective(int index) async {
    final controller = TextEditingController(text: _editableObjectives[index]);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF262A36),
        title: const Text(
          'Modifier l\'objectif',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Entrez le nouvel objectif',
            hintStyle: TextStyle(color: Color(0xFF8c919c)),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF1D9E75)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF1D9E75), width: 2),
            ),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Annuler',
              style: TextStyle(color: Color(0xFF8c919c)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D9E75),
            ),
            child: const Text('Sauvegarder'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _editableObjectives[index] = result;
      });

      // Sauvegarder dans Supabase
      final user = _supabase.auth.currentUser;
      if (user != null) {
        await _learningService.updateObjectives(
          userId: user.id,
          weekNumber: _currentProgram.weekNumber,
          objectives: _editableObjectives,
        );
      }
    }

    controller.dispose();
  }

  Widget _buildSessionParameters() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: _buildParameterCard(
            value: '${_currentProgram.series}',
            label: 'Séries',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 1,
          child: _buildParameterCard(
            value: _currentProgram.repetitions,
            label: 'Répétitions',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 1,
          child: _buildParameterCard(
            value: _currentProgram.rest,
            label: 'Repos',
          ),
        ),
      ],
    );
  }

  Widget _buildParameterCard({required String value, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF171B27),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Lexend',
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Lexend',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Color(0xFFC0C7D3),
              letterSpacing: 1.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkloadSection() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0f3322),
        border: Border.all(
          color: const Color(0xFF1D9E75),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Background Icon
          Positioned(
            right: -16,
            bottom: -16,
            child: Icon(
              Icons.analytics_outlined,
              size: 80,
              color: const Color(0xFF1D9E75).withOpacity(0.1),
            ),
          ),

          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Focus technique',
                style: TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1D9E75),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Analyse biomécanique en temps réel',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1D9E75).withOpacity(0.8),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessThreshold() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF262A36).withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SEUIL DE RÉUSSITE',
                    style: TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFC0C7D3),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'TET% requis',
                    style: TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Text(
                '≤ ${_currentProgram.tetThreshold.toInt()}%',
                style: const TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Progress Bar
          Stack(
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF313441),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              // Current Progress
              FractionallySizedBox(
                widthFactor: _currentTET / 100,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D9E75),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              // Threshold Line
              Positioned(
                left: MediaQuery.of(context).size.width * 0.25 - 48,
                child: Container(
                  width: 2,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current: ${_currentTET.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1D9E75),
                  letterSpacing: 0.5,
                ),
              ),
              const Text(
                'Target Line',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFC0C7D3),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Parse le nombre max de répétitions depuis une string comme "6-8", "10", "8-10"
  int _parseMaxReps(String repetitions) {
    // Si format "X-Y", prendre la valeur max Y
    if (repetitions.contains('-')) {
      final parts = repetitions.split('-');
      return int.tryParse(parts.last.trim()) ?? 10;
    }
    // Sinon valeur directe
    return int.tryParse(repetitions.trim()) ?? 10;
  }

  Widget _buildCTAButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F131E),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              // Parser le nombre max de répétitions depuis le programme
              final maxReps = _parseMaxReps(_currentProgram.repetitions);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CalibrationScreen(
                    maxReps: maxReps,
                    weekRepetitions: _currentProgram.repetitions,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D9E75),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  'DÉMARRER LA SESSION TECHNIQUE',
                  style: TextStyle(
                    fontFamily: 'Lexend',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(width: 12),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
