import 'package:flutter/material.dart';
import 'learning_mode_screen.dart';

class SessionScreen extends StatelessWidget {
  const SessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F1A),
      body: SafeArea(
        child: Column(
          children: [
            // TopAppBar
            _buildTopAppBar(),

            // Main Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    const Text(
                      'Démarrer une session',
                      style: TextStyle(
                        color: Color(0xFFFFFFFF),
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Prêt pour votre prochain défi ?',
                      style: TextStyle(
                        color: const Color(0xFFDFE2F2).withOpacity(0.7),
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Mode Selection Cards
                    Expanded(
                      child: Builder(
                        builder: (context) => _buildModeCard(
                          title: 'APPRENTISSAGE',
                          subtitle: 'Perfectionnez votre technique avec l\'IA',
                          icon: Icons.menu_book,
                          color: const Color(0xFF1D9E75),
                          buttonText: 'Lancer la phase technique',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const LearningModeScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Expanded(
                      child: _buildModeCard(
                        title: 'ENTRAÎNEMENT',
                        subtitle: 'Suivi de vélocité (VBT) et charges',
                        icon: Icons.fitness_center,
                        color: const Color(0xFFA1C9FF),
                        buttonText: 'Lancer la session force',
                        onTap: () {
                          // TODO: Navigate to training mode
                        },
                      ),
                    ),
                  ],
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF0B0F1A),
      ),
      child: Row(
        children: [
          // Menu Button
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.menu,
              color: Color(0xFF64748B),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Logo
          const Text(
            'SQUATANALYSE',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Color(0xFF378ADD),
            ),
          ),
          const Spacer(),
          // Profile Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: const Color(0xFF262a36),
              border: Border.all(
                color: const Color(0x4D414751),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuAWDKHDjcWSO4QGnNk7tPPxDjS0BwIWWVAsIzuybLucmlcnNOF1bQIRvZuZPASep02PUpM0bpKTiv4iV0vL1EuoNte41WFzoVQE3wBeCZRA5abAV-4EPpR-_igiLwuS__mTOdUJQegR4QDOSvGxzd354NbTlPip1_bwndsuXMsNkLy6kgRlcNOz3fssR560KOXIVgMByvMYZ9PLmWzJlOa8QB5zb3TAVIer5-fcIOTGrAzbE1i6GoCY3KUO3U8Bo-6C8gxAgjO04w8',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.person,
                    color: Color(0xFF8c919c),
                    size: 24,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF171B27),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background Icon
            Positioned(
              top: -24,
              right: -24,
              child: Icon(
                icon,
                size: 140,
                color: color.withOpacity(0.1),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Icon Container
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: color.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 24,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Title
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // Subtitle
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: const Color(0xFFDFE2F2).withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Button Text with Arrow
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          buttonText.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: color,
                        size: 10,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
