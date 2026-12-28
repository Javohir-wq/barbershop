import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Full-screen blurred photo backdrop in iOS style.
/// It sits behind every page, so all transparent screens share one background.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        ColoredBox(color: dark ? AppColors.black : AppColors.lightBg),
        Transform.scale(
          scale: 1.18,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Image.asset(
              'assets/images/hero.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [
                      Colors.black.withValues(alpha: 0.72),
                      const Color(0xFF1B0B0D).withValues(alpha: 0.80),
                      Colors.black.withValues(alpha: 0.90),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.84),
                      const Color(0xFFF7EFE4).withValues(alpha: 0.86),
                      const Color(0xFFF1E6D8).withValues(alpha: 0.90),
                    ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
