import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// Full-screen vertical gradient using the pastel_kawaii palette.
class GradientBackground extends StatelessWidget {
  const GradientBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background, AppColors.backgroundAlt],
        ),
      ),
      child: child,
    );
  }
}
