import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Guess the Number game — Golden Yellow & Black theme.
/// The app picks a secret number 1-100; user guesses with Higher/Lower hints.
class GuessNumberScreen extends StatefulWidget {
  const GuessNumberScreen({super.key});

  @override
  State<GuessNumberScreen> createState() => _GuessNumberScreenState();
}

class _GuessNumberScreenState extends State<GuessNumberScreen> {
  static const int _maxNumber = 100;
  static const int _maxGuesses = 10;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  late int _secret;
  List<_GuessResult> _guesses = [];
  bool _won = false;
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _secret = Random().nextInt(_maxNumber) + 1;
    _guesses = [];
    _won = false;
    _gameOver = false;
    _controller.clear();
  }

  void _submitGuess() {
    final input = int.tryParse(_controller.text.trim());
    if (input == null || input < 1 || input > _maxNumber) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'أدخل رقماً بين 1 و $_maxNumber',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    _controller.clear();
    _focusNode.requestFocus();

    final hint = input == _secret
        ? _HintType.correct
        : input < _secret
        ? _HintType.higher
        : _HintType.lower;

    setState(() {
      _guesses.insert(0, _GuessResult(guess: input, hint: hint));
      if (hint == _HintType.correct) {
        _won = true;
        _gameOver = true;
      } else if (_guesses.length >= _maxGuesses) {
        _gameOver = true;
      }
    });

    if (_gameOver) {
      Future.delayed(const Duration(milliseconds: 300), _showEndDialog);
    }
  }

  void _showEndDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1400),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          _won ? '🏆 أحسنت!' : '😔 انتهت المحاولات!',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            color: _won ? const Color(0xFFFFD700) : Colors.white70,
            fontSize: 24,
          ),
        ),
        content: Text(
          _won
              ? 'وجدت الرقم في ${_guesses.length} محاولة!'
              : 'الرقم كان $_secret',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(color: Colors.white70, fontSize: 18),
          textDirection: TextDirection.rtl,
        ),
        actions: [
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                'لعبة جديدة',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                setState(() => _startGame());
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _maxGuesses - _guesses.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'تخمين الرقم',
          style: GoogleFonts.cairo(
            color: const Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFFFFD700)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1200), Color(0xFF0A0800), Color(0xFF000000)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Range & attempts header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _InfoChip(label: '1 − 100', icon: Icons.numbers_rounded),
                    _InfoChip(
                      label: 'متبقي: $remaining',
                      icon: Icons.favorite_rounded,
                      color: remaining <= 3
                          ? Colors.redAccent
                          : const Color(0xFFFFD700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Big mystery number display
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.symmetric(vertical: 22),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700).withAlpha(15),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFFFD700).withAlpha(100),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    _gameOver && !_won ? '$_secret' : '?',
                    style: GoogleFonts.orbitron(
                      fontSize: 64,
                      color: _gameOver && !_won
                          ? Colors.redAccent
                          : const Color(0xFFFFD700),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        enabled: !_gameOver,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          hintText: 'أدخل رقماً',
                          hintStyle: GoogleFonts.cairo(
                            color: Colors.white30,
                            fontSize: 16,
                          ),
                          filled: true,
                          fillColor: Colors.white.withAlpha(10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFFFFD700),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFFFFD700),
                              width: 2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(
                              color: const Color(0xFFFFD700).withAlpha(80),
                            ),
                          ),
                        ),
                        onSubmitted: (_) => _submitGuess(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _gameOver ? null : _submitGuess,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: _gameOver
                              ? Colors.white12
                              : const Color(0xFFFFD700),
                          shape: BoxShape.circle,
                          boxShadow: _gameOver
                              ? []
                              : [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFFFD700,
                                    ).withAlpha(100),
                                    blurRadius: 16,
                                    spreadRadius: 2,
                                  ),
                                ],
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          color: _gameOver ? Colors.white30 : Colors.black,
                          size: 32,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Guesses list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _guesses.length,
                  itemBuilder: (_, i) {
                    final r = _guesses[i];
                    return _GuessRow(result: r);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _InfoChip({
    required this.label,
    required this.icon,
    this.color = const Color(0xFFFFD700),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.cairo(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

enum _HintType { correct, higher, lower }

class _GuessResult {
  final int guess;
  final _HintType hint;
  const _GuessResult({required this.guess, required this.hint});
}

class _GuessRow extends StatelessWidget {
  final _GuessResult result;
  const _GuessRow({required this.result});

  @override
  Widget build(BuildContext context) {
    final isCorrect = result.hint == _HintType.correct;
    final isHigher = result.hint == _HintType.higher;
    final color = isCorrect
        ? Colors.greenAccent
        : isHigher
        ? Colors.orangeAccent
        : Colors.lightBlueAccent;
    final icon = isCorrect
        ? Icons.check_circle_rounded
        : isHigher
        ? Icons.arrow_upward_rounded
        : Icons.arrow_downward_rounded;
    final label = isCorrect
        ? 'صحيح!'
        : isHigher
        ? 'أعلى ⬆'
        : 'أقل ⬇';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(100)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${result.guess}',
              style: GoogleFonts.orbitron(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
