import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../services/learning_service.dart';
import 'session_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class AthleteDashboardScreen extends StatefulWidget {
  const AthleteDashboardScreen({super.key});

  @override
  State<AthleteDashboardScreen> createState() => _AthleteDashboardScreenState();
}

class _AthleteDashboardScreenState extends State<AthleteDashboardScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final LearningService _learningService = LearningService();
  int _currentIndex = 0;

  late Future<_AthleteProfile> _profileFuture;
  double _currentTET = 0.0;
  List<Map<String, dynamic>> _tetHistory = [];

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
    _loadTETData();
  }

  Future<void> _loadTETData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final latestTET = await _learningService.getLatestTET(user.id);
      final history =
          await _learningService.getTETHistory(userId: user.id, limit: 10);

      setState(() {
        _currentTET = latestTET;
        _tetHistory = history;
      });
    } catch (e) {
      // Silently fail - will show 0% if no data
    }
  }

  Future<_AthleteProfile> _loadProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    final local = await _readFromSqlite(user.id);
    if (local != null) {
      return local;
    }

    final remote = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (remote == null) {
      throw Exception("Profil athlète introuvable.");
    }

    return _AthleteProfile(
      nom: remote['nom'] as String?,
      prenom: remote['prenom'] as String?,
      age: (remote['age'] as num?)?.toInt(),
      weightKg: (remote['poids'] as num?)?.toDouble(),
      heightCm: (remote['taille'] as num?)?.toDouble(),
      gender: remote['genre'] as String?,
      experience: remote['experience'] as String?,
    );
  }

  Future<_AthleteProfile?> _readFromSqlite(String userId) async {
    try {
      final databasePath = await getDatabasesPath();
      final path = join(databasePath, 'smart_squat.db');

      final db = await openDatabase(path, version: 2);

      final profiles = await db.query(
        'profiles',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (profiles.isEmpty) return null;

      final profileRow = profiles.first;

      if (profileRow['type'] != 'athlete') return null;

      return _AthleteProfile(
        nom: profileRow['nom'] as String?,
        prenom: profileRow['prenom'] as String?,
        age: profileRow['age'] as int?,
        weightKg: (profileRow['poids'] as num?)?.toDouble(),
        heightCm: (profileRow['taille'] as num?)?.toDouble(),
        gender: profileRow['genre'] as String?,
        experience: profileRow['experience'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  Widget _buildCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return const SessionScreen();
      case 2:
        return const HistoryScreen();
      case 3:
        return const ProfileScreen();
      default:
        return _buildDashboardContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F1A),
      body: _buildCurrentScreen(),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildDashboardContent() {
    return SafeArea(
      child: FutureBuilder<_AthleteProfile>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF378ADD),
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Impossible de charger le profil :\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            );
          }

          final profile = snapshot.data;
          if (profile == null) {
            return const Center(
              child: Text(
                'Aucune donnée enregistrée pour le moment.',
                style: TextStyle(color: Color(0xFFDFE2F2)),
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF171b27).withOpacity(0.8),
                    border: const Border(
                      bottom: BorderSide(
                        color: Color(0x0DFFFFFF),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Avatar
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF313441), Color(0xFF262a36)],
                          ),
                          border: Border.all(
                            color: const Color(0x4D414751),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Color(0xFF8c919c),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // User info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ATHLETE',
                              style: TextStyle(
                                color: const Color(0xFF378ADD),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.8,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.prenom ?? 'Athlète',
                              style: const TextStyle(
                                color: Color(0xFFDFE2F2),
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Logo center
                      Column(
                        children: [
                          Text(
                            'ATHLETIC',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                              color: const Color(0xFF378ADD),
                            ),
                          ),
                          Text(
                            'PRECISION',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 4,
                              color: Colors.white.withOpacity(0.4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 48),
                      // Settings
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: Color(0xFF64748B),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Quick Metrics
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            label: 'TET%',
                            value: '${_currentTET.toStringAsFixed(0)}%',
                            color: const Color(0xFF1D9E75),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildMetricCard(
                            label: '1RM',
                            value: '0kg',
                            color: const Color(0xFF378ADD),
                            hasBorder: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildMetricCard(
                            label: 'MCV',
                            value: '0.00',
                            subtitle: 'M/S',
                            color: const Color(0xFFc084fc),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Chart 1: TET%
                    _buildChartCard(
                      title: 'TET% - COURBE D\'APPRENTISSAGE',
                      subtitle: 'Efficiency optimization',
                      icon: Icons.trending_down,
                      iconColor: const Color(0xFF1D9E75),
                      chartWidget: _buildEmptyChart(
                        color: const Color(0xFF1D9E75),
                        yLabels: ['100%', '75%', '50%', '25%', '0%'],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Chart 2: 1RM + MCV
                    _buildChartCard(
                      title: '1RM + MCV - PROGRESSION',
                      subtitle: 'Power & Velocity',
                      icon: Icons.show_chart,
                      iconColor: const Color(0xFF378ADD),
                      chartWidget: _buildEmptyChart(
                        color: const Color(0xFF378ADD),
                        yLabels: ['120', '90', '60', '30', '0'],
                        showSecondary: true,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // CTA Button
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _currentIndex = 1;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF378ADD),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text(
                              'NOUVELLE SESSION',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(width: 12),
                            Icon(Icons.arrow_forward, size: 20),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Status Section
                    Text(
                      'STATUT DE PERFORMANCE',
                      style: TextStyle(
                        color: const Color(0xFF8c919c),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status Cards Grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.1,
                      children: [
                        _buildStatusCard(
                          title: 'Phase Apprentissage',
                          subtitle: 'TET% stabilisé',
                          value: '0%',
                          color: const Color(0xFF1D9E75),
                          badge: 'Success',
                        ),
                        _buildStatusCard(
                          title: 'Progression 1RM',
                          subtitle: 'Puissance accrue',
                          value: '+0kg',
                          color: const Color(0xFF378ADD),
                          icon: Icons.trending_up,
                        ),
                        _buildStatusCard(
                          title: 'Zone Hypertrophie',
                          subtitle: '0.00 m/s',
                          value: '',
                          color: const Color(0xFFc084fc),
                          icon: Icons.speed,
                          isPulsing: true,
                        ),
                        _buildStatusCard(
                          title: 'Fatigue Contrôlée',
                          subtitle: '0% / 25%',
                          value: '',
                          color: const Color(0xFFffb86f),
                          icon: Icons.battery_full,
                          showProgress: true,
                          progress: 0.0,
                          showFab: true,
                        ),
                      ],
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    String? subtitle,
    required Color color,
    bool hasBorder = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF171b27),
        borderRadius: BorderRadius.circular(13),
        border: hasBorder
            ? const Border(
                top: BorderSide(color: Color(0xFF378ADD), width: 2),
              )
            : null,
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFF8c919c),
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF8c919c),
                fontSize: 7,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Widget chartWidget,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF262a36),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFFDFE2F2),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle.toUpperCase(),
                      style: TextStyle(
                        color: const Color(0xFF8c919c),
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(icon, color: iconColor, size: 24),
            ],
          ),
          const SizedBox(height: 16),
          chartWidget,
        ],
      ),
    );
  }

  Widget _buildEmptyChart({
    required Color color,
    required List<String> yLabels,
    bool showSecondary = false,
  }) {
    return SizedBox(
      height: 140,
      child: Row(
        children: [
          // Y-axis labels
          SizedBox(
            width: 32,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: yLabels
                  .map((label) => Text(
                        label,
                        style: TextStyle(
                          color: color.withOpacity(0.7),
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(width: 8),
          // Chart area
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: Colors.white.withOpacity(0.1)),
                  bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
              ),
              child: Stack(
                children: [
                  // Grid lines
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      5,
                      (index) => Container(
                        height: 1,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  // Empty state text
                  Center(
                    child: Text(
                      'Aucune donnée',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard({
    required String title,
    required String subtitle,
    required String value,
    required Color color,
    String? badge,
    IconData? icon,
    bool isPulsing = false,
    bool showProgress = false,
    double progress = 0.0,
    bool showFab = false,
  }) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF171b27),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.05),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (icon != null)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    )
                  else
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: color.withOpacity(0.1),
                          width: 3,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          value,
                          style: TextStyle(
                            color: color,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badge.toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  color: const Color(0xFF8c919c),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFFDFE2F2),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (showProgress) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 4,
                  ),
                ),
              ],
            ],
          ),
        ),
        // FAB Overlay
        if (showFab)
          Positioned(
            bottom: 12,
            right: 12,
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FloatingActionButton.small(
                onPressed: () {
                  // TODO: Implement fatigue control
                },
                backgroundColor: const Color(0xFF378ADD),
                elevation: 0,
                child: const Icon(
                  Icons.monitor_heart,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AthleteProfile {
  const _AthleteProfile({
    this.nom,
    this.prenom,
    this.age,
    this.weightKg,
    this.heightCm,
    this.gender,
    this.experience,
  });

  final String? nom;
  final String? prenom;
  final int? age;
  final double? weightKg;
  final double? heightCm;
  final String? gender;
  final String? experience;
}
