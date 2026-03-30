import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Difficulty ───────────────────────────────────────────────────
enum CardMatchDifficulty { easy, medium, hard }

extension CardMatchDifficultyExt on CardMatchDifficulty {
  String get label {
    switch (this) {
      case CardMatchDifficulty.easy:
        return 'سهل';
      case CardMatchDifficulty.medium:
        return 'متوسط';
      case CardMatchDifficulty.hard:
        return 'صعب';
    }
  }

  String get gridDesc {
    switch (this) {
      case CardMatchDifficulty.easy:
        return '2 × 4';
      case CardMatchDifficulty.medium:
        return '3 × 4';
      case CardMatchDifficulty.hard:
        return '4 × 4';
    }
  }

  int get columns {
    switch (this) {
      case CardMatchDifficulty.easy:
        return 2;
      case CardMatchDifficulty.medium:
        return 3;
      case CardMatchDifficulty.hard:
        return 4;
    }
  }

  int get totalCards {
    switch (this) {
      case CardMatchDifficulty.easy:
        return 8;
      case CardMatchDifficulty.medium:
        return 12;
      case CardMatchDifficulty.hard:
        return 16;
    }
  }

  Color get color {
    switch (this) {
      case CardMatchDifficulty.easy:
        return Colors.greenAccent;
      case CardMatchDifficulty.medium:
        return Colors.orangeAccent;
      case CardMatchDifficulty.hard:
        return Colors.redAccent;
    }
  }
}

// Full emoji pool — pick the first N/2 pairs per difficulty
const _allEmojis = [
  '🍎',
  '⚽',
  '🚗',
  '💎',
  '🎲',
  '🎸',
  '🗼',
  '🌈',
  '🦊',
  '🐬',
  '🍕',
  '🎯',
  '🌙',
  '🔥',
  '🦋',
  '🍜',
];

// ─── Difficulty Selection Screen ──────────────────────────────────
class CardMatchDifficultyScreen extends StatelessWidget {
  const CardMatchDifficultyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'البطاقات',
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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), Color(0xFF0F3460)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(15),
                    border: Border.all(
                      color: Colors.indigoAccent.withAlpha(150),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.indigoAccent.withAlpha(60),
                        blurRadius: 28,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.style_rounded,
                    size: 46,
                    color: Colors.indigoAccent,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'اختر المستوى',
                  style: GoogleFonts.cairo(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'كلما زاد الشبك، صعبت اللعبة!',
                  style: GoogleFonts.cairo(color: Colors.white54, fontSize: 15),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 40),
                ...CardMatchDifficulty.values.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _DifficultyBtn(difficulty: d),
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

class _DifficultyBtn extends StatelessWidget {
  final CardMatchDifficulty difficulty;
  const _DifficultyBtn({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final c = difficulty.color;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CardMatchScreen(difficulty: difficulty),
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 22),
        decoration: BoxDecoration(
          color: c.withAlpha(20),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.withAlpha(150), width: 1.5),
          boxShadow: [
            BoxShadow(color: c.withAlpha(40), blurRadius: 14, spreadRadius: 1),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: c.withAlpha(40),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  difficulty.gridDesc,
                  style: TextStyle(
                    color: c,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                difficulty.label,
                style: GoogleFonts.cairo(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: c, size: 18),
          ],
        ),
      ),
    );
  }
}

// ─── Game Screen ──────────────────────────────────────────────────
class CardMatchScreen extends StatefulWidget {
  final CardMatchDifficulty difficulty;
  const CardMatchScreen({super.key, required this.difficulty});

  @override
  State<CardMatchScreen> createState() => _CardMatchScreenState();
}

class _CardMatchScreenState extends State<CardMatchScreen>
    with TickerProviderStateMixin {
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

  int get _pairs => widget.difficulty.totalCards ~/ 2;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    final emojis = _allEmojis.take(_pairs).toList();
    _cards = [...emojis, ...emojis]..shuffle();
    _flipped = List.filled(widget.difficulty.totalCards, false);
    _matched = List.filled(widget.difficulty.totalCards, false);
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
      final a = _selected[0], b = _selected[1];
      if (_cards[a] == _cards[b]) {
        setState(() {
          _matched[a] = true;
          _matched[b] = true;
          _matchedPairs++;
        });
        _selected.clear();
        _locked = false;
        if (_matchedPairs == _pairs) {
          _stopwatch.stop();
          _timer.cancel();
          Future.delayed(const Duration(milliseconds: 300), _showWinDialog);
        }
      } else {
        Future.delayed(const Duration(milliseconds: 850), () {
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
          'أكملت ${widget.difficulty.label}\nفي $_moves حركة · $_elapsed ث',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(color: Colors.white70, fontSize: 17),
          textDirection: TextDirection.rtl,
        ),
        actions: [
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                'العب مجدداً',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _elapsed = 0;
                  _timer.cancel();
                  _initGame();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cols = widget.difficulty.columns;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'البطاقات · ${widget.difficulty.label}',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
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
              // Stats row
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Stat(
                      icon: Icons.touch_app,
                      label: 'الحركات',
                      value: '$_moves',
                    ),
                    _Stat(
                      icon: Icons.timer,
                      label: 'الوقت',
                      value: '$_elapsed ث',
                    ),
                    _Stat(
                      icon: Icons.favorite,
                      label: 'الأزواج',
                      value: '$_matchedPairs / $_pairs',
                    ),
                  ],
                ),
              ),
              // Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemCount: widget.difficulty.totalCards,
                    itemBuilder: (_, i) => _CardTile(
                      emoji: _cards[i],
                      revealed: _flipped[i] || _matched[i],
                      matched: _matched[i],
                      onTap: () => _onCardTap(i),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Stat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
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

class _CardTile extends StatelessWidget {
  final String emoji;
  final bool revealed;
  final bool matched;
  final VoidCallback onTap;
  const _CardTile({
    required this.emoji,
    required this.revealed,
    required this.matched,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: revealed
            ? Container(
                key: const ValueKey('front'),
                decoration: BoxDecoration(
                  color: matched
                      ? Colors.deepPurple.shade800.withAlpha(200)
                      : const Color(0xFF2D2D44),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: matched ? Colors.deepPurpleAccent : Colors.white30,
                    width: matched ? 2 : 1,
                  ),
                  boxShadow: matched
                      ? [
                          BoxShadow(
                            color: Colors.deepPurpleAccent.withAlpha(100),
                            blurRadius: 14,
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 32)),
                ),
              )
            : Container(
                key: const ValueKey('back'),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2C5364), Color(0xFF203A43)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Center(
                  child: Icon(
                    Icons.question_mark_rounded,
                    color: Colors.white38,
                    size: 30,
                  ),
                ),
              ),
      ),
    );
  }
}
