import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoachDashboardScreen extends StatefulWidget {
  const CoachDashboardScreen({super.key});

  @override
  State<CoachDashboardScreen> createState() => _CoachDashboardScreenState();
}

class _CoachDashboardScreenState extends State<CoachDashboardScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  late Future<_CoachProfile> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<_CoachProfile> _loadProfile() async {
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
    final metadata = Map<String, dynamic>.from(user.userMetadata ?? {});
    final coachDetails =
        (metadata['coach_details'] ?? {}) as Map<String, dynamic>;

    if (remote == null) {
      throw Exception('Profil coach introuvable.');
    }

    return _CoachProfile(
      age: (remote['age'] as num?)?.toInt(),
      gender: remote['genre'] as String?,
      clientsBracket: remote['clients'] as String?,
      experienceYears: (coachDetails['experience_years'] as num?)?.toInt(),
      specialties: coachDetails['specialties']?.toString(),
      credentials: coachDetails['credentials']?.toString(),
    );
  }

  Future<_CoachProfile?> _readFromSqlite(String userId) async {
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
      if (profileRow['type'] != 'coach') return null;

      Map<String, dynamic> coachDetails = {};
      final metadataJson = profileRow['metadata'] as String?;
      if (metadataJson != null) {
        final parsed = SupabaseHelpers.deserializeJson(metadataJson);
        coachDetails =
            Map<String, dynamic>.from((parsed['coach_details'] ?? {}) as Map);
      }

      return _CoachProfile(
        age: (profileRow['age'] as num?)?.toInt(),
        gender: profileRow['genre'] as String?,
        clientsBracket: profileRow['clients'] as String?,
        experienceYears: (coachDetails['experience_years'] as num?)?.toInt(),
        specialties: coachDetails['specialties']?.toString(),
        credentials: coachDetails['credentials']?.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F1A),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B0F1A),
        title: const Text(
          'TABLEAU COACH',
          style: TextStyle(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: FutureBuilder<_CoachProfile>(
          future: _profileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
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
                  'Aucune donnée coach enregistrée.',
                  style: TextStyle(color: Color(0xFFDFE2F2)),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profil coach',
                    style: TextStyle(
                      color: Color(0xFFDFE2F2),
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildInfoGrid(profile),
                  const SizedBox(height: 32),
                  if (profile.specialties?.isNotEmpty == true)
                    _buildTextCard('SPÉCIALITÉS', profile.specialties!),
                  if (profile.credentials?.isNotEmpty == true) ...[
                    const SizedBox(height: 18),
                    _buildTextCard('CERTIFICATIONS', profile.credentials!),
                  ],
                  const SizedBox(height: 60),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoGrid(_CoachProfile profile) {
    final info = <_InfoItem>[
      _InfoItem('Âge', profile.age != null ? '${profile.age} ans' : '—'),
      _InfoItem('Genre', profile.gender ?? '—'),
      _InfoItem('Clients', profile.clientsBracket ?? '—'),
      _InfoItem(
          'Expérience',
          profile.experienceYears != null
              ? '${profile.experienceYears} ans'
              : '—'),
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: info
          .map(
            (item) => Container(
              width: 180,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF141824),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF8B97B5),
                      fontSize: 11,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.value,
                    style: const TextStyle(
                      color: Color(0xFFDFE2F2),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildTextCard(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF8B97B5),
              fontSize: 11,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              color: Color(0xFFDFE2F2),
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoachProfile {
  const _CoachProfile({
    this.age,
    this.gender,
    this.clientsBracket,
    this.experienceYears,
    this.specialties,
    this.credentials,
  });

  final int? age;
  final String? gender;
  final String? clientsBracket;
  final int? experienceYears;
  final String? specialties;
  final String? credentials;
}

class _InfoItem {
  const _InfoItem(this.label, this.value);

  final String label;
  final String value;
}

class SupabaseHelpers {
  static Map<String, dynamic> deserializeJson(String source) {
    try {
      return Map<String, dynamic>.from(jsonDecode(source));
    } catch (_) {
      return {};
    }
  }
}
