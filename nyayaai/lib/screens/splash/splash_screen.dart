import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotateCtrl;

  @override
  void initState() {
    super.initState();
    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;
    final auth = ref.read(authProvider);
    context.go(auth.isLoggedIn ? '/dashboard' : '/login');
  }

  @override
  void dispose() {
    _rotateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Rotating glow ring + logo
            Stack(alignment: Alignment.center, children: [
              RotationTransition(
                turns: _rotateCtrl,
                child: Container(
                  width: 140, height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(colors: [
                      AppTheme.primaryIndigo.withOpacity(0),
                      AppTheme.primaryIndigo.withOpacity(0.8),
                      AppTheme.accentGold.withOpacity(0.5),
                      AppTheme.primaryIndigo.withOpacity(0),
                    ]),
                  ),
                ),
              ),
              Container(
                width: 110, height: 110,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.cardDark,
                ),
                child: const Icon(Icons.balance, size: 52,
                    color: AppTheme.accentGold),
              ),
            ])
            .animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.5, 0.5)),

            const SizedBox(height: 32),

            Text('NyayaAI',
              style: GoogleFonts.inter(
                fontSize: 38, fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ).animate().fadeIn(delay: 400.ms, duration: 500.ms)
                      .slideY(begin: 0.3),

            const SizedBox(height: 8),

            Text('AI-Powered Bail Prediction System',
              style: GoogleFonts.inter(
                fontSize: 14, color: Colors.white54,
                letterSpacing: 0.5,
              ),
            ).animate().fadeIn(delay: 700.ms, duration: 500.ms),

            const SizedBox(height: 48),

            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryIndigo),
                borderRadius: BorderRadius.circular(4),
              ),
            ).animate().fadeIn(delay: 900.ms),

            const SizedBox(height: 16),
            Text('Initializing legal intelligence…',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white38),
            ).animate().fadeIn(delay: 1000.ms),
          ],
        ),
      ),
    );
  }
}
