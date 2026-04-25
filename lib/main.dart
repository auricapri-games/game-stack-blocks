import 'package:flutter/material.dart';

import 'ds/app_theme.dart';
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
      theme: AppTheme.light(),
      home: const SplashScreen(),
    );
  }
}
