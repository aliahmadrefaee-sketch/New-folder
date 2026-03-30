import 'dart:ui';
import 'package:flutter/material.dart';
import '../../home/screens/home_screen.dart';

// ─── Liquid Glass Palette ────────────────────────────────────────────────────
const _kNeonCyan   = Color(0xFF00F5FF);
const _kNeonPurple = Color(0xFFC084FC);
const _kNeonPink   = Color(0xFFFF2D87);
const _kDeepBg     = Color(0xFF0A0F1E);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Fade-in animation for the logo
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  // Pulse glow for the outer ring
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    // ── Logo fade-in + scale-up ──────────────────────────────────────────────
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _scaleAnim = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );

    // ── Subtle glow pulse ────────────────────────────────────────────────────
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Start the fade-in after a short pause
    Future.delayed(const Duration(milliseconds: 300),
        () => _fadeController.forward());

    // Navigate to home after 3.2 s
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 900),
            pageBuilder: (_, __, ___) => const HomeScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kDeepBg,
      body: Stack(
        children: [
          // ── Liquid ambient orbs ──────────────────────────────────────────
          Positioned(
            top: -120,
            left: -80,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonCyan.withAlpha(55),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -100,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonPurple.withAlpha(55),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.5,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonPink.withAlpha(40),
              ),
            ),
          ),

          // ── Blur layer ──────────────────────────────────────────────────
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
            child: Container(color: Colors.transparent),
          ),

          // ── Central logo ────────────────────────────────────────────────
          Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Pulsing glow ring + logo
                    AnimatedBuilder(
                      animation: _pulseAnim,
                      builder: (context, child) {
                        return Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _kNeonCyan
                                    .withAlpha((160 * _pulseAnim.value).toInt()),
                                blurRadius: 60 * _pulseAnim.value,
                                spreadRadius: 14 * _pulseAnim.value,
                              ),
                              BoxShadow(
                                color: _kNeonPurple
                                    .withAlpha((90 * _pulseAnim.value).toInt()),
                                blurRadius: 90 * _pulseAnim.value,
                                spreadRadius: 20 * _pulseAnim.value,
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.gamepad_rounded,
                            size: 100,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Glass pill subtitle
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(18),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                                color: Colors.white.withAlpha(60), width: 0.8),
                          ),
                          child: const Text(
                            '4 FUN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 8,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Tagline
                    Text(
                      'ألعاب اجتماعية ممتعة',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: Colors.white.withAlpha(160),
                        fontSize: 15,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom loading shimmer bar ───────────────────────────────────
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Center(
                child: SizedBox(
                  width: 160,
                  height: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.white.withAlpha(25),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(_kNeonCyan.withAlpha(200)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
