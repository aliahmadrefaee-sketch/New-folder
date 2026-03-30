import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen>
    with TickerProviderStateMixin {
  static const _emojis = ['🍎', '⚽', '🚗', '💎', '🎲', '🎸', '🗼', '🌈'];

  late List<String> _cards;
  late List<bool> _flipped;
  late List<bool> _matched;
  final List<int> _selected = [];
  bool _locked = false;
  int _moves = 0;
  int _matchedPairs = 0;
  late Stopwatch _stopwatch;
  late Timer _timer;
  int _elapsed = 0;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    _cards = [..._emojis, ..._emojis]..shuffle();
    _flipped = List.filled(16, false);
    _matched = List.filled(16, false);
    _selected.clear();
    _locked = false;
    _moves = 0;
    _matchedPairs = 0;
    _stopwatch = Stopwatch()..start();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed = _stopwatch.elapsed.inSeconds);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _onCardTap(int index) {
    if (_locked || _flipped[index] || _matched[index]) return;
    setState(() {
      _flipped[index] = true;
      _selected.add(index);
    });

    if (_selected.length == 2) {
      _locked = true;
      _moves++;
      final a = _selected[0];
      final b = _selected[1];
      if (_cards[a] == _cards[b]) {
        setState(() {
          _matched[a] = true;
          _matched[b] = true;
          _matchedPairs++;
        });
        _selected.clear();
        _locked = false;
        if (_matchedPairs == _emojis.length) {
          _stopwatch.stop();
          _timer.cancel();
          _showWinDialog();
        }
      } else {
        Future.delayed(const Duration(milliseconds: 900), () {
          if (!mounted) return;
          setState(() {
            _flipped[a] = false;
            _flipped[b] = false;
          });
          _selected.clear();
          _locked = false;
        });
      }
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          '🎉 أحسنت!',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(color: Colors.white, fontSize: 24),
        ),
        content: Text(
          // ignore: unnecessary_brace_in_string_interps
          'أكملت اللعبة في $_moves حركة\nالوقت: ${_elapsed}ث',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(color: Colors.white70, fontSize: 18),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _elapsed = 0;
                  _initGame();
                });
              },
              child: Text(
                'العب مرة أخرى',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: () => setState(() {
              _elapsed = 0;
              _timer.cancel();
              _initGame();
            }),
          ),
        ],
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
          child: Column(
            children: [
              // Stats
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStat(
                      label: 'الحركات',
                      value: '$_moves',
                      icon: Icons.touch_app,
                    ),
                    _buildStat(
                      label: 'الوقت',
                      // ignore: unnecessary_brace_in_string_interps
                      value: '${_elapsed}ث',
                      icon: Icons.timer,
                    ),
                    _buildStat(
                      label: 'الأزواج',
                      value: '$_matchedPairs / ${_emojis.length}',
                      icon: Icons.favorite,
                    ),
                  ],
                ),
              ),
              // Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                        ),
                    itemCount: 16,
                    itemBuilder: (context, index) => _buildCard(index),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(int index) {
    final revealed = _flipped[index] || _matched[index];
    final isMatched = _matched[index];

    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: revealed
            ? Container(
                key: ValueKey('front_$index'),
                decoration: BoxDecoration(
                  color: isMatched
                      ? Colors.deepPurple.shade800.withAlpha(200)
                      : const Color(0xFF2D2D44),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isMatched ? Colors.deepPurpleAccent : Colors.white30,
                    width: isMatched ? 2 : 1,
                  ),
                  boxShadow: isMatched
                      ? [
                          BoxShadow(
                            color: Colors.deepPurpleAccent.withAlpha(100),
                            blurRadius: 16,
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    _cards[index],
                    style: const TextStyle(fontSize: 34),
                  ),
                ),
              )
            : Container(
                key: ValueKey('back_$index'),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2C5364), Color(0xFF203A43)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Center(
                  child: Icon(
                    Icons.question_mark_rounded,
                    color: Colors.white38,
                    size: 32,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.deepPurpleAccent, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.cairo(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
