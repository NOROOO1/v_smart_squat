import 'package:flutter/material.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFDFE2F2),
          side: const BorderSide(color: Color(0xFF2A3045), width: 1.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          backgroundColor: const Color(0xFF141824),
        ),
        child: const _GoogleButtonContent(),
      ),
    );
  }
}

class _GoogleButtonContent extends StatelessWidget {
  const _GoogleButtonContent();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        _GoogleLogo(),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            'Continuer avec Google',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();

  @override
  Widget build(BuildContext context) {
    const double size = 22;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Cercle bleu
          Positioned(
            left: 0,
            top: size * 0.18,
            child: Container(
              width: size * 0.72,
              height: size * 0.72,
              decoration: const BoxDecoration(
                color: Color(0xFF4285F4),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Cercle rouge
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: size * 0.54,
              height: size * 0.54,
              decoration: const BoxDecoration(
                color: Color(0xFFEA4335),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Cercle jaune
          Positioned(
            right: size * 0.05,
            bottom: size * 0.02,
            child: Container(
              width: size * 0.42,
              height: size * 0.42,
              decoration: const BoxDecoration(
                color: Color(0xFFFBBC05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Cercle vert
          Positioned(
            left: size * 0.07,
            bottom: 0,
            child: Container(
              width: size * 0.48,
              height: size * 0.48,
              decoration: const BoxDecoration(
                color: Color(0xFF34A853),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Trait blanc (barre horizontale du G)
          Positioned(
            right: size * 0.05,
            top: size * 0.42,
            child: Container(
              width: size * 0.32,
              height: size * 0.18,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
