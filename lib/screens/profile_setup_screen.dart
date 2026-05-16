import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' hide context;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'athlete_dashboard.dart';
import 'coach_dashboard.dart';

enum UserRole { athlete, coach }

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();

  final TextEditingController _coachYearsController = TextEditingController();
  final TextEditingController _coachSpecialtyController =
      TextEditingController();
  final TextEditingController _coachCredentialsController =
      TextEditingController();

  UserRole _role = UserRole.athlete;
  String _selectedGender = 'HOMME';
  String _selectedExperience = 'Débutant';
  String _selectedClients = '1-5';

  bool _isLoading = false;

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _coachYearsController.dispose();
    _coachSpecialtyController.dispose();
    _coachCredentialsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F1A),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B0F1A),
        centerTitle: true,
        title: const Text(
          'PROFILE SETUP',
          style: TextStyle(
            color: Color(0xFFDFE2F2),
            fontWeight: FontWeight.w500,
            letterSpacing: 1.4,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFDFE2F2)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bienvenue',
                  style: TextStyle(
                    color: Color(0xFFDFE2F2),
                    fontWeight: FontWeight.w700,
                    fontSize: 40,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Complétez votre profil pour une analyse précise',
                  style: TextStyle(
                    color: Color(0xFFC2C6D2),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 36),
                _buildRoleSelector(),
                const SizedBox(height: 36),
                _buildBaseMetrics(),
                const SizedBox(height: 32),
                _buildSectionTitle('Genre'),
                const SizedBox(height: 14),
                _buildGenderSelector(),
                const SizedBox(height: 32),
                if (_role == UserRole.athlete) ...[
                  _buildSectionTitle("Niveau d'expérience"),
                  const SizedBox(height: 12),
                  _buildExperienceSelector(),
                ] else ...[
                  _buildSectionTitle('Nombre de clients'),
                  const SizedBox(height: 14),
                  _buildClientSelector(),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Détails coach'),
                  const SizedBox(height: 12),
                  _buildCoachInputs(),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            color: const Color(0xCC0B0F1A),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF185FA5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'CONTINUER',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF8C919C),
        fontSize: 9,
        letterSpacing: 2.2,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          _buildRoleSegment(UserRole.athlete, 'Athlète'),
          const SizedBox(width: 6),
          _buildRoleSegment(UserRole.coach, 'Coach'),
        ],
      ),
    );
  }

  Widget _buildRoleSegment(UserRole role, String label) {
    final bool isSelected = _role == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _role = role),
        child: AnimatedContainer(
          height: 44,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF185FA5) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label.toUpperCase(),
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFFC2C6D2),
              fontWeight: FontWeight.w600,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBaseMetrics() {
    const spacing = 16.0;
    final double fullWidth = MediaQuery.of(context).size.width - 48;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricBentoCard(
                label: 'ÂGE',
                controller: _ageController,
                keyboardType: TextInputType.number,
                validator: (value) => _validateInt(value, min: 10, max: 99),
                inputFormatters:
                    _inputFormattersForKeyboard(TextInputType.number),
              ),
            ),
            const SizedBox(width: spacing),
            Expanded(
              child: _MetricBentoCard(
                label: 'POIDS',
                unit: 'KG',
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) =>
                    _validateDouble(value, min: 35, max: 300, label: 'Poids'),
                inputFormatters: _inputFormattersForKeyboard(
                  const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: spacing),
        SizedBox(
          width: fullWidth,
          child: _MetricBentoCard(
            label: 'TAILLE',
            unit: 'CM',
            controller: _heightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) =>
                _validateDouble(value, min: 120, max: 230, label: 'Taille'),
            inputFormatters: _inputFormattersForKeyboard(
              const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelector() {
    const genders = ['HOMME', 'FEMME'];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: genders
          .map(
            (gender) => _buildSelectablePill(
              label: gender,
              selected: _selectedGender == gender,
              onTap: () => setState(() => _selectedGender = gender),
            ),
          )
          .toList(),
    );
  }

  Widget _buildExperienceSelector() {
    const experiences = ['Débutant', 'Intermédiaire', 'Avancé'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: experiences
          .map(
            (exp) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () => setState(() => _selectedExperience = exp),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141824),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: _selectedExperience == exp
                          ? const Color(0xFF185FA5)
                          : Colors.transparent,
                      width: 1.6,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        exp,
                        style: const TextStyle(
                          color: Color(0xFFDFE2F2),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _ExperienceRadio(isSelected: _selectedExperience == exp),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildClientSelector() {
    const ranges = ['1-5', '6-15', '16-30', '30+'];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: ranges
          .map(
            (range) => _buildSelectablePill(
              label: range,
              selected: _selectedClients == range,
              onTap: () => setState(() => _selectedClients = range),
            ),
          )
          .toList(),
    );
  }

  Widget _buildCoachInputs() {
    final double fullWidth = MediaQuery.of(context).size.width - 48;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: fullWidth,
          child: _SurfaceInputCard(
            label: "Années d'expérience",
            controller: _coachYearsController,
            keyboardType: TextInputType.number,
            validator: (value) => _validateOptionalInt(value, min: 0, max: 60),
            inputFormatters: _inputFormattersForKeyboard(TextInputType.number),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: fullWidth,
          child: _SurfaceInputCard(
            label: 'Spécialités (séparées par virgule)',
            controller: _coachSpecialtyController,
            maxLines: 2,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: fullWidth,
          child: _SurfaceInputCard(
            label: 'Certifications / Diplômes',
            controller: _coachCredentialsController,
            maxLines: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildSelectablePill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return _SelectablePill(
      label: label,
      selected: selected,
      onTap: onTap,
    );
  }

  List<TextInputFormatter>? _inputFormattersForKeyboard(TextInputType type) {
    if (type == TextInputType.number) {
      return [FilteringTextInputFormatter.digitsOnly];
    }
    if (type == const TextInputType.numberWithOptions(decimal: true)) {
      return [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]'))];
    }
    return null;
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilisateur non connecté.')),
      );
      return;
    }

    final int age = int.parse(_ageController.text.trim());
    final double weight =
        _normalizeDouble(_weightController.text.trim()) ?? 0.0;
    final double height =
        _normalizeDouble(_heightController.text.trim()) ?? 0.0;

    final bool isAthlete = _role == UserRole.athlete;

    final Map<String, dynamic> coachDetails = {};
    if (!isAthlete) {
      final int? years = int.tryParse(_coachYearsController.text.trim());
      if (years != null) {
        coachDetails['experience_years'] = years;
      }
      if (_coachSpecialtyController.text.trim().isNotEmpty) {
        coachDetails['specialties'] = _coachSpecialtyController.text.trim();
      }
      if (_coachCredentialsController.text.trim().isNotEmpty) {
        coachDetails['credentials'] = _coachCredentialsController.text.trim();
      }
    }

    final Map<String, dynamic> profilePayload = {
      'id': user.id,
      'type': isAthlete ? 'athlete' : 'coach',
      'age': age,
      'poids': weight,
      'taille': height,
      'genre': _selectedGender,
      if (isAthlete) 'experience': _selectedExperience,
      if (!isAthlete) 'clients': _selectedClients,
    };

    final Map<String, dynamic> metadataPayload = {
      'role': profilePayload['type'],
      'gender': _selectedGender,
      'base_metrics': {
        'age': age,
        'weight_kg': weight,
        'height_cm': height,
      },
      if (isAthlete) 'experience_level': _selectedExperience,
      if (!isAthlete) 'client_bracket': _selectedClients,
      if (!isAthlete) 'coach_details': coachDetails,
    }..removeWhere((_, value) => value == null);

    setState(() => _isLoading = true);

    try {
      await _supabase.from('profiles').upsert(profilePayload);
      await _supabase.auth.updateUser(
        UserAttributes(data: metadataPayload),
      );

      await _saveToSqlite(
        user.id,
        profilePayload: profilePayload,
        coachDetails: !isAthlete ? coachDetails : null,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil enregistré avec succès ✅')),
      );

      await Future<void>.delayed(const Duration(milliseconds: 350));

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => isAthlete
              ? const AthleteDashboardScreen()
              : const CoachDashboardScreen(),
        ),
      );
    } on PostgrestException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur Supabase : ${error.message}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sauvegarde : $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveToSqlite(
    String userId, {
    required Map<String, dynamic> profilePayload,
    Map<String, dynamic>? coachDetails,
  }) async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'smart_squat.db');

    final db = await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE profiles(
            id TEXT PRIMARY KEY,
            type TEXT,
            age INTEGER,
            poids REAL,
            taille REAL,
            genre TEXT,
            experience TEXT,
            clients TEXT,
            metadata TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE coach_profiles(
            user_id TEXT PRIMARY KEY,
            experience_years INTEGER,
            specialties TEXT,
            credentials TEXT,
            clients TEXT,
            FOREIGN KEY(user_id) REFERENCES profiles(id)
          )
        ''');
      },
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS profiles(
        id TEXT PRIMARY KEY,
        type TEXT,
        age INTEGER,
        poids REAL,
        taille REAL,
        genre TEXT,
        experience TEXT,
        clients TEXT,
        metadata TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS coach_profiles(
        user_id TEXT PRIMARY KEY,
        experience_years INTEGER,
        specialties TEXT,
        credentials TEXT,
        clients TEXT,
        FOREIGN KEY(user_id) REFERENCES profiles(id)
      )
    ''');

    try {
      await db.execute('ALTER TABLE profiles ADD COLUMN metadata TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE profiles ADD COLUMN clients TEXT');
    } catch (_) {}

    final jsonMetadata = jsonEncode({
      if (coachDetails != null && coachDetails.isNotEmpty)
        'coach_details': coachDetails,
    });

    final Map<String, dynamic> profileRow = {
      ...profilePayload,
      'metadata': jsonMetadata,
      if (!profilePayload.containsKey('experience')) 'experience': null,
      if (!profilePayload.containsKey('clients')) 'clients': null,
    };

    await db.insert(
      'profiles',
      profileRow,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    if (coachDetails != null) {
      final Map<String, dynamic> coachRow = {
        'user_id': userId,
        'experience_years': coachDetails['experience_years'],
        'specialties': coachDetails['specialties'],
        'credentials': coachDetails['credentials'],
        'clients': profilePayload['clients'],
      };

      await db.insert(
        'coach_profiles',
        coachRow,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  String? _validateInt(String? value, {required int min, required int max}) {
    if (value == null || value.trim().isEmpty) {
      return 'Champ requis';
    }
    final int? number = int.tryParse(value.trim());
    if (number == null) {
      return 'Entrez un nombre entier';
    }
    if (number < min || number > max) {
      return 'Valeur entre $min et $max';
    }
    return null;
  }

  String? _validateOptionalInt(String? value, {int? min, int? max}) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final int? number = int.tryParse(value.trim());
    if (number == null) {
      return 'Nombre entier attendu';
    }
    if (min != null && number < min) {
      return 'Minimum $min';
    }
    if (max != null && number > max) {
      return 'Maximum $max';
    }
    return null;
  }

  String? _validateDouble(String? value,
      {required double min, required double max, required String label}) {
    if (value == null || value.trim().isEmpty) {
      return 'Champ requis';
    }
    final double? number = _normalizeDouble(value.trim());
    if (number == null) {
      return 'Valeur numérique attendue';
    }
    if (number < min || number > max) {
      return '$label entre ${min.toStringAsFixed(0)} et ${max.toStringAsFixed(0)}';
    }
    return null;
  }

  double? _normalizeDouble(String value) {
    if (value.isEmpty) return null;
    final normalized = value.replaceAll(',', '.');
    return double.tryParse(normalized);
  }
}

class _MetricBentoCard extends StatelessWidget {
  const _MetricBentoCard({
    required this.label,
    required this.controller,
    this.unit,
    this.keyboardType,
    this.validator,
    this.inputFormatters,
  });

  final String label;
  final String? unit;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF8C919C),
                  fontSize: 9,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 6),
                Text(
                  unit!,
                  style: const TextStyle(
                    color: Color(0xFF185FA5),
                    fontSize: 9,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const Spacer(),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            inputFormatters: inputFormatters,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Color(0xFFDFE2F2),
              fontSize: 40,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.4,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              hintText: '—',
              hintStyle: TextStyle(
                color: Color(0xFF2A3045),
                fontSize: 40,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SurfaceInputCard extends StatelessWidget {
  const _SurfaceInputCard({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF8C919C),
              fontSize: 9,
              letterSpacing: 2.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            maxLines: maxLines,
            inputFormatters: inputFormatters,
            style: const TextStyle(
              color: Color(0xFFDFE2F2),
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              hintText: '—',
              hintStyle: TextStyle(
                color: Color(0xFF536079),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? const Color(0xFF185FA5) : const Color(0xFF2A3045),
            width: 1.8,
          ),
          color: selected ? const Color(0x33185FA5) : Colors.transparent,
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: selected ? const Color(0xFF185FA5) : const Color(0xFFC2C6D2),
            fontWeight: FontWeight.w600,
            fontSize: 11,
            letterSpacing: 1.6,
          ),
        ),
      ),
    );
  }
}

class _ExperienceRadio extends StatelessWidget {
  const _ExperienceRadio({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF185FA5) : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isSelected ? const Color(0xFF185FA5) : const Color(0xFF2A3045),
          width: 1.8,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF0B0F1A),
                borderRadius: BorderRadius.circular(4),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
