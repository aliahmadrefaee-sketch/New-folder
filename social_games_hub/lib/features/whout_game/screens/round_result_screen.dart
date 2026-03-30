import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/player_data.dart';
import 'whout_category_screen.dart';

const _kNeonTeal = Color(0xFF2DD4BF);
const _kNeonPurple = Color(0xFFC084FC);
const _kNeonCoral = Color(0xFFFF7A85);
const _kDeepBackground = Color(0xFF1E293B);

class RoundResultScreen extends StatelessWidget {
  final List<PlayerData> allPlayers;
  final List<RoundRole> roles;
  final Map<String, String?> votes;
  final int correctVotes;

  const RoundResultScreen({
    super.key,
    required this.allPlayers,
    required this.roles,
    required this.votes,
    required this.correctVotes,
  });

  RoundRole? get _outRole {
    try {
      return roles.firstWhere((r) => r.isOut);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final out = _outRole;
    final outName = out?.player.name ?? '—';
    final total = allPlayers.length;
    final outCaught = correctVotes >= total / 2;

    final sorted = List<PlayerData>.from(allPlayers)
      ..sort((a, b) => b.score.compareTo(a.score));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'النتيجة',
          style: GoogleFonts.cairo(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Container(color: _kDeepBackground),
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: outCaught ? _kNeonTeal.withAlpha(90) : _kNeonCoral.withAlpha(90),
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
                color: _kNeonPurple.withAlpha(70),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30.0, sigmaY: 30.0),
            child: Container(color: Colors.transparent),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildGlassCard(
                    shadowColor: outCaught ? _kNeonTeal : _kNeonCoral,
                    child: Column(
                      children: [
                        Text(
                          outCaught ? '✅ تم اكتشافه!' : '🎉 نجا برا السالفة!',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'برا السالفة كان: $outName',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'الكلمة السرية: ${out?.secretWord ?? "—"}',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            color: outCaught ? _kNeonTeal : _kNeonCoral,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassCard(
                    shadowColor: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'نتائج التصويت',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...allPlayers.map((voter) {
                          final voted = votes[voter.name] ?? '—';
                          final correct = voted == outName;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              textDirection: TextDirection.rtl,
                              children: [
                                Row(
                                  textDirection: TextDirection.rtl,
                                  children: [
                                    Icon(
                                      correct ? Icons.check_circle : Icons.cancel,
                                      color: correct ? _kNeonTeal : _kNeonCoral,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${voter.name} ← $voted',
                                      textDirection: TextDirection.rtl,
                                      style: GoogleFonts.cairo(color: Colors.white, fontSize: 16),
                                    ),
                                  ],
                                ),
                                if (correct)
                                  Text(
                                    '+1 🏆',
                                    style: GoogleFonts.cairo(
                                      color: _kNeonTeal,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                        if (!outCaught)
                          Container(
                            margin: const EdgeInsets.only(top: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _kNeonCoral.withAlpha(30),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: _kNeonCoral.withAlpha(100)),
                            ),
                            child: Text(
                              '$outName نجا ولم يُكتشف → +2 نقاط لـ $outName',
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.cairo(
                                color: const Color(0xFFFF9D8A),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassCard(
                    shadowColor: _kNeonPurple,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'لوحة المتصدرين',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...sorted.asMap().entries.map((entry) {
                          final rank = entry.key + 1;
                          final p = entry.value;
                          final medal = rank == 1
                              ? '🥇'
                              : rank == 2
                                  ? '🥈'
                                  : rank == 3
                                      ? '🥉'
                                      : '$rank.';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              textDirection: TextDirection.rtl,
                              children: [
                                Row(
                                  textDirection: TextDirection.rtl,
                                  children: [
                                    Text(medal, style: const TextStyle(fontSize: 22)),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      textDirection: TextDirection.rtl,
                                      children: [
                                        Text(p.name, style: GoogleFonts.cairo(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                        Text('OUT: ${p.outCount}/2', style: GoogleFonts.cairo(color: Colors.grey, fontSize: 12)),
                                      ],
                                    ),
                                  ],
                                ),
                                Text('${p.score} نقطة', style: GoogleFonts.cairo(color: _kNeonTeal, fontSize: 18, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: _buildLiquidButton(
                          label: 'جولة جديدة',
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WhoutCategoryScreen(players: allPlayers),
                              ),
                            );
                          },
                          gradient: [_kNeonPurple, const Color(0xFF9333EA)],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildLiquidButton(
                          label: 'إنهاء الجلسة',
                          onPressed: () {
                            for (final p in allPlayers) {
                              p.outCount = 0;
                              p.score = 0;
                            }
                            Navigator.of(context).popUntil((r) => r.isFirst);
                          },
                          gradient: [_kNeonCoral, const Color(0xFFE11D48)],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard({required Widget child, required Color shadowColor}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(20),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withAlpha(50)),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withAlpha(20),
            blurRadius: 20,
            spreadRadius: 2,
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(24),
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
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: LinearGradient(colors: gradient),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withAlpha(100),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
