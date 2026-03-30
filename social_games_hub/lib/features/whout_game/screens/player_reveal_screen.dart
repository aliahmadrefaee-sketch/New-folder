import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/player_data.dart';
import 'leader_dashboard_screen.dart';

// ─── Liquid Glass Constants ──────────────────────────────────────────────────
const _kNeonTeal = Color(0xFF2DD4BF);
const _kNeonCoral = Color(0xFFFF7A85);
const _kCoralGradient = [Color(0xFFFF7A85), Color(0xFFFF9D8A)];
const _kTealGradient = [Color(0xFF2DD4BF), Color(0xFF0D9488)];

enum _RevealStep {
  passPhone,
  showRole,
  blindFinish,
}

class PlayerRevealScreen extends StatefulWidget {
  final List<RoundRole> roles;
  final List<PlayerData> allPlayers;

  const PlayerRevealScreen({
    super.key,
    required this.roles,
    required this.allPlayers,
  });

  @override
  State<PlayerRevealScreen> createState() => _PlayerRevealScreenState();
}

class _PlayerRevealScreenState extends State<PlayerRevealScreen> {
  int _index = 0;
  _RevealStep _step = _RevealStep.passPhone;

  bool get _isLast => _index == widget.roles.length - 1;
  RoundRole get _current => widget.roles[_index];

  void _onReady() => setState(() => _step = _RevealStep.showRole);

  void _onUnderstood() {
    if (_isLast) {
      setState(() => _step = _RevealStep.blindFinish);
    } else {
      setState(() {
        _index++;
        _step = _RevealStep.passPhone;
      });
    }
  }

  void _revealToLeader() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LeaderDashboardScreen(
          allPlayers: widget.allPlayers,
          roles: widget.roles,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // ── Ambient Liquid Background ──
          Container(color: const Color(0xFF1E293B)), // Deep Base
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonCoral.withAlpha(90),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonTeal.withAlpha(70),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30.0, sigmaY: 30.0),
            child: Container(color: Colors.transparent),
          ),
          
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: switch (_step) {
                _RevealStep.passPhone => _buildPassPhone(key: const ValueKey(1)),
                _RevealStep.showRole => _buildRoleCard(key: const ValueKey(2)),
                _RevealStep.blindFinish => _buildBlindFinish(key: const ValueKey(3)),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard({required Widget child, required Color shadowColor}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withAlpha(60),
            blurRadius: 20,
            spreadRadius: 5,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(20),
              borderRadius: BorderRadius.circular(35),
              border: Border.all(
                color: Colors.white.withAlpha(150),
                width: 0.5,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildLiquidButton({
    required String label,
    required VoidCallback onPressed,
    required List<Color> gradient,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: 65,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(35),
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white.withAlpha(150), width: 0.5),
          boxShadow: [
            BoxShadow(
              color: gradient.last.withAlpha(100),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPassPhone({Key? key}) {
    return Center(
      key: key,
      child: _buildGlassCard(
        shadowColor: _kNeonTeal,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: _kTealGradient),
                boxShadow: [
                  BoxShadow(color: _kNeonTeal.withAlpha(100), blurRadius: 20)
                ],
              ),
              child: const Icon(Icons.phone_android_rounded, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 32),
            Text(
              'مرر الهاتف إلى',
              style: GoogleFonts.cairo(fontSize: 22, color: Colors.white70, fontWeight: FontWeight.w600),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 12),
            Text(
              _current.player.name,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                shadows: [Shadow(color: Colors.black26, blurRadius: 10)],
              ),
            ),
            const SizedBox(height: 48),
            _buildLiquidButton(
              label: 'أنا جاهز',
              onPressed: _onReady,
              gradient: _kTealGradient,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard({Key? key}) {
    final isOut = _current.isOut;
    final gradient = isOut ? _kCoralGradient : _kTealGradient;
    final iconColor = isOut ? _kNeonCoral : _kNeonTeal;
    final icon = isOut ? Icons.person_off_rounded : Icons.check_circle_rounded;

    return Center(
      key: key,
      child: _buildGlassCard(
        shadowColor: iconColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: gradient),
                boxShadow: [
                  BoxShadow(color: iconColor.withAlpha(100), blurRadius: 20)
                ],
              ),
              child: Icon(icon, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 32),
            Text(
              isOut ? 'أنت برا السالفة!' : 'أنت داخل السالفة',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isOut ? 'حاول التخمين، الموضوع عن:' : 'الكلمة السرية هي:',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isOut ? _current.categoryName : _current.secretWord,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: iconColor,
                shadows: [Shadow(color: iconColor.withAlpha(150), blurRadius: 15)],
              ),
            ),
            const SizedBox(height: 48),
            _buildLiquidButton(
              label: 'تم الفهم (إخفاء)',
              onPressed: _onUnderstood,
              gradient: gradient,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlindFinish({Key? key}) {
    return Center(
      key: key,
      child: _buildGlassCard(
        shadowColor: _kNeonTeal,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: _kTealGradient),
                boxShadow: [
                  BoxShadow(color: _kNeonTeal.withAlpha(100), blurRadius: 20)
                ],
              ),
              child: const Icon(Icons.lock_rounded, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 32),
            Text(
              'تم توزيع جميع الأدوار!',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'مرر الهاتف إلى القائد الآن',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 48),
            _buildLiquidButton(
              label: '🔑  عرض النتائج',
              onPressed: _revealToLeader,
              gradient: _kTealGradient,
            ),
          ],
        ),
      ),
    );
  }
}
