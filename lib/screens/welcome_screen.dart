import 'package:flutter/material.dart';

import 'login_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isChecked = false;

  static const Color _primaryBlue = Color(0xFF2267AD);
  static const Color _disabledBlue = Color(0xFF1A385A);
  static const Color _cardColor = Color(0xFF161B22);

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _primaryBlue.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: _primaryBlue,
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFFE6EDF3),
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  void _onContinue() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // 1. Logo Smart Squat
              Center(
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    color: const Color(0xFF101521),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: _primaryBlue.withValues(alpha: 0.35),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Image.asset(
                      'assets/images/smart_squat_logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 36),

              // 3. Image Squelette (Espace réservé)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F141B),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: const Color(0xFF1E2532), width: 1.5),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_outlined,
                            color: Color(0xFF30363D), size: 60),
                        SizedBox(height: 10),
                        Text(
                          'Image Squelette Biomécanique',
                          style: TextStyle(color: Color(0xFF8B949E)),
                        )
                      ],
                    ),
                  ),
                  // Indication : Vous pourrez remplacer ce child par :
                  // Image.asset('assets/images/skeleton_squat.png', fit: BoxFit.cover)
                ),
              ),

              const SizedBox(height: 30),

              // 4. Carte d'information
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoItem(
                      Icons.analytics_outlined,
                      'Analyse biomécanique en temps réel pour chaque répétition.',
                    ),
                    const SizedBox(height: 10),
                    _buildInfoItem(
                      Icons.visibility_outlined,
                      'Vision par ordinateur dédiée au squat, 100% hors-ligne.',
                    ),
                    const SizedBox(height: 10),
                    _buildInfoItem(
                      Icons.health_and_safety_outlined,
                      'Feedback immédiat pour prévenir les blessures et progresser.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 5. Checkbox Conditions
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _isChecked,
                      onChanged: (bool? value) {
                        setState(() {
                          _isChecked = value ?? false;
                        });
                      },
                      activeColor: _primaryBlue,
                      side:
                          const BorderSide(color: Color(0xFF30363D), width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "J'accepte les conditions d'utilisation et la politique de confidentialité",
                      style: TextStyle(
                        color: Color(0xFF8B949E),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 6. Bouton Continuer
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isChecked ? _onContinue : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue, // Couleur quand activé
                    disabledBackgroundColor:
                        _disabledBlue, // Couleur quand désactivé
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continuer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
