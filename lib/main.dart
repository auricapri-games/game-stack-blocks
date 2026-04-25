import 'package:flutter/material.dart';

import 'ds/app_colors.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const GameStackBlocksApp());
}

class GameStackBlocksApp extends StatelessWidget {
  const GameStackBlocksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stack Blocks',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
