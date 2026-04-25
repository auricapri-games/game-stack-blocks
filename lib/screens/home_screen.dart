import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../widgets/cta_button.dart';
import '../widgets/gradient_background.dart';
import '../widgets/icon_pill_button.dart';
import 'gameplay_screen.dart';
import 'legal_screen.dart';
import 'level_select_screen.dart';
import 'remove_ads_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await ConsentService.load();
      if (!mounted) return;
      await ConsentService.ensureConsent(context);
    });
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getInt('best_score') ?? 0;
    if (!mounted) return;
    setState(() => _best = v);
  }

  void _push(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Image.asset(
                  'assets/sprites/mascot.png',
                  width: 150,
                  height: 150,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Stack Blocks',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Toque para empilhar. Acerte para crescer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),
                _BestScoreCard(value: _best),
                const Spacer(),
                CtaButton(
                  label: 'JOGAR',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => _push(const GameplayScreen()),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconPillButton(
                      icon: Icons.layers_outlined,
                      label: 'Fases',
                      onPressed: () => _push(const LevelSelectScreen()),
                    ),
                    IconPillButton(
                      icon: Icons.settings_outlined,
                      label: 'Ajustes',
                      onPressed: () => _push(const SettingsScreen()),
                    ),
                    IconPillButton(
                      icon: Icons.block_outlined,
                      label: 'Sem ads',
                      onPressed: () => _push(const RemoveAdsScreen()),
                    ),
                    IconPillButton(
                      icon: Icons.gavel_outlined,
                      label: 'Termos',
                      onPressed: () => _push(const GameLegalScreen()),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BestScoreCard extends StatelessWidget {
  const _BestScoreCard({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/sprites/star.png', width: 32, height: 32),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'RECORDE',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                value.toString().padLeft(3, '0'),
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
