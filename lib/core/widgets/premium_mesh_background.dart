import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PremiumMeshBackground extends StatelessWidget {
  final Widget child;

  const PremiumMeshBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // 1. Deep Space Solid Backdrop
        Container(
          color: const Color(0xFF07080C),
        ),

        // 2. Positioned Glowing Nebulas
        // Nebula 1: Indigo/Purple (Top Left)
        Positioned(
          top: -size.height * 0.25,
          left: -size.width * 0.2,
          child: Container(
            width: size.width * 0.9,
            height: size.width * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.neonPurple.withOpacity(0.24),
                  AppColors.neonPurple.withOpacity(0.04),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),

        // Nebula 2: Mint/Cyan (Center Right)
        Positioned(
          top: size.height * 0.2,
          right: -size.width * 0.3,
          child: Container(
            width: size.width * 1.0,
            height: size.width * 1.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.neonMint.withOpacity(0.18),
                  AppColors.neonMint.withOpacity(0.03),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),

        // Nebula 3: Hot Pink (Bottom Left/Center)
        Positioned(
          bottom: -size.height * 0.2,
          left: -size.width * 0.1,
          child: Container(
            width: size.width * 0.8,
            height: size.width * 0.8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.neonPink.withOpacity(0.15),
                  AppColors.neonPink.withOpacity(0.02),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),

        // 3. ImageFilter backdrop blur to melt the circles together into a organic glowing mesh
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 110, sigmaY: 110),
            child: Container(
              color: Colors.transparent,
            ),
          ),
        ),

        // 4. Subtle Digital Fine Grid Overlay (for tech-premium details)
        Positioned.fill(
          child: Opacity(
            opacity: 0.015,
            child: Image.network(
              'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?q=80&w=256',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
            ),
          ),
        ),

        // 5. The Actual Content
        Positioned.fill(
          child: child,
        ),
      ],
    );
  }
}
