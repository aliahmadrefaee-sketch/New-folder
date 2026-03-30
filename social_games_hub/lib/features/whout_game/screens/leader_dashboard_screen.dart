import 'dart:async';
import 'package:flutter/material.dart';
import '../models/player_data.dart';
import 'voting_screen.dart';

class LeaderDashboardScreen extends StatefulWidget {
  final List<PlayerData> allPlayers;
  final List<RoundRole> roles;

  const LeaderDashboardScreen({
    super.key,
    required this.allPlayers,
    required this.roles,
  });

  @override
  State<LeaderDashboardScreen> createState() => _LeaderDashboardScreenState();
}

class _LeaderDashboardScreenState extends State<LeaderDashboardScreen> {
  static const int _totalSeconds = 180;
  int _timerSeconds = _totalSeconds;
  Timer? _timer;

  RoundRole? get _outRole {
    try {
      return widget.roles.firstWhere((r) => r.isOut);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _timerSeconds = _totalSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_timerSeconds > 0) {
          _timerSeconds--;
        } else {
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  void _goToVoting() {
    _timer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            VotingScreen(allPlayers: widget.allPlayers, roles: widget.roles),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final out = _outRole;
    final timerDone = _timerSeconds == 0;
    final timerColor = _timerSeconds <= 30 ? Colors.red : Colors.green;

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة القائد'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── OUT player reveal (leader-only) ──────────────────────
            if (out != null)
              Card(
                color: Colors.red.shade900,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'اللاعب "برا السالفة"',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        out.player.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الكلمة: ${out.secretWord}  |  الفئة: ${out.categoryName}',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),

            // ── Discussion Timer ──────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    const Text(
                      'وقت النقاش',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _fmt(_timerSeconds),
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: timerColor,
                      ),
                    ),
                    if (timerDone)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          '⏰ انتهى الوقت!',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Start Voting Button ───────────────────────────────────
            ElevatedButton.icon(
              onPressed: _goToVoting,
              icon: const Icon(Icons.how_to_vote),
              label: Text(
                timerDone ? 'بدء التصويت الآن!' : 'بدء التصويت مبكراً',
                style: const TextStyle(fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: timerDone ? Colors.green : Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
