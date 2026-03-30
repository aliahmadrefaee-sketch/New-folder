import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'card_match_screen.dart';
import 'pattern_master_screen.dart';

/// Hub screen for Memory Match — lets the user pick a mode.
class MemoryMatchHub extends StatelessWidget {
  const MemoryMatchHub({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'لعبة الذاكرة',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.deepPurpleAccent.withAlpha(150),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurpleAccent.withAlpha(60),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.grid_view_rounded,
                    size: 52,
                    color: Colors.deepPurpleAccent,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'اختر نمط اللعبة',
                  style: GoogleFonts.cairo(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'قدرتان مختلفتان للذاكرة!',
                  style: GoogleFonts.cairo(color: Colors.white54, fontSize: 16),
                ),
                const SizedBox(height: 48),
                _ModeCard(
                  icon: Icons.style_rounded,
                  title: 'البطاقات',
                  subtitle: 'Card Match',
                  description: 'اقلب البطاقات وابحث عن الأزواج',
                  gradientColors: const [Color(0xFF2C3E9A), Color(0xFF1A237E)],
                  accentColor: Colors.indigoAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CardMatchDifficultyScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _ModeCard(
                  icon: Icons.bolt_rounded,
                  title: 'النمط المفقود',
                  subtitle: 'Pattern Master',
                  description: 'احفظ التسلسل وأعد تطبيقه!',
                  gradientColors: const [Color(0xFF6A0080), Color(0xFF4A0060)],
                  accentColor: Colors.purpleAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PatternMasterScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String description;
  final List<Color> gradientColors;
  final Color accentColor;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.gradientColors,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: accentColor.withAlpha(100), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accentColor.withAlpha(50),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: accentColor.withAlpha(40),
                shape: BoxShape.circle,
                border: Border.all(color: accentColor.withAlpha(120)),
              ),
              child: Icon(icon, size: 32, color: accentColor),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: accentColor.withAlpha(200),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      color: Colors.white60,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: accentColor, size: 20),
          ],
        ),
      ),
    );
  }
}
