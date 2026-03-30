import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/player_data.dart';
import 'round_result_screen.dart';

const _kNeonTeal = Color(0xFF2DD4BF);
const _kNeonPurple = Color(0xFFC084FC);
const _kNeonCoral = Color(0xFFFF7A85);
const _kDeepBackground = Color(0xFF1E293B);

class VotingScreen extends StatefulWidget {
  final List<PlayerData> allPlayers;
  final List<RoundRole> roles;

  const VotingScreen({
    super.key,
    required this.allPlayers,
    required this.roles,
  });

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  late final Map<String, String?> _votes;

  @override
  void initState() {
    super.initState();
    _votes = {for (final p in widget.allPlayers) p.name: null};
  }

  bool get _allVoted => _votes.values.every((v) => v != null);

  RoundRole? get _outRole {
    try {
      return widget.roles.firstWhere((r) => r.isOut);
    } catch (_) {
      return null;
    }
  }

  void _submitVotes() {
    final out = _outRole;
    if (out == null) return;

    final outName = out.player.name;
    final totalPlayers = widget.allPlayers.length;
    int correctVotes = 0;

    for (final entry in _votes.entries) {
      if (entry.value == outName) correctVotes++;
    }

    for (final p in widget.allPlayers) {
      if (_votes[p.name] == outName) {
        p.score += 1;
      }
    }

    final outPlayer = out.player;
    if (correctVotes < totalPlayers / 2) {
      outPlayer.score += 2;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RoundResultScreen(
          allPlayers: widget.allPlayers,
          roles: widget.roles,
          votes: Map.unmodifiable(_votes),
          correctVotes: correctVotes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerNames = widget.allPlayers.map((p) => p.name).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'التصويت',
          style: GoogleFonts.cairo(
              color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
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
            top: -50,
            left: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonPurple.withAlpha(90),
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
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'كل لاعب يصوت: من هو برا السالفة؟',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: widget.allPlayers.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final voter = widget.allPlayers[i];
                      final choices = playerNames.where((n) => n != voter.name).toList();
                      final isVoted = _votes[voter.name] != null;

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isVoted ? _kNeonTeal : Colors.white.withAlpha(50),
                            width: 1,
                          ),
                          boxShadow: isVoted
                              ? [BoxShadow(color: _kNeonTeal.withAlpha(40), blurRadius: 10)]
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      voter.name,
                                      textDirection: TextDirection.rtl,
                                      style: GoogleFonts.cairo(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 4,
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _votes[voter.name],
                                        hint: Text(
                                          'يشك في...',
                                          style: GoogleFonts.cairo(color: Colors.white54),
                                          textDirection: TextDirection.rtl,
                                        ),
                                        dropdownColor: _kDeepBackground.withAlpha(240),
                                        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                                        isExpanded: true,
                                        items: choices
                                            .map((name) => DropdownMenuItem(
                                                  value: name,
                                                  child: Text(
                                                    name,
                                                    textDirection: TextDirection.rtl,
                                                    style: GoogleFonts.cairo(color: Colors.white),
                                                  ),
                                                ))
                                            .toList(),
                                        onChanged: (val) {
                                          setState(() => _votes[voter.name] = val);
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: GestureDetector(
                    onTap: _allVoted ? _submitVotes : null,
                    child: Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: LinearGradient(
                          colors: _allVoted
                              ? [_kNeonCoral, const Color(0xFFFF9D8A)]
                              : [Colors.grey.shade700, Colors.grey.shade600],
                        ),
                        boxShadow: _allVoted
                            ? [BoxShadow(color: _kNeonCoral.withAlpha(100), blurRadius: 15, offset: const Offset(0, 5))]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          _allVoted ? 'إرسال الأصوات 🚀' : 'انتظر حتى يصوت الجميع...',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
