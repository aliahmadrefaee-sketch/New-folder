import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Simon-Says style "Pattern Master" game.
/// Shows a flashing sequence; user must tap the same sequence.
class PatternMasterScreen extends StatefulWidget {
  const PatternMasterScreen({super.key});

  @override
  State<PatternMasterScreen> createState() => _PatternMasterScreenState();
}

class _PatternMasterScreenState extends State<PatternMasterScreen> {
  static const _colors = [
    Color(0xFFE53935), // Red
    Color(0xFF1E88E5), // Blue
    Color(0xFF43A047), // Green
    Color(0xFFFDD835), // Yellow
  ];
  static const _labels = ['أحمر', 'أزرق', 'أخضر', 'أصفر'];

  final List<int> _sequence = [];
  final List<int> _playerInput = [];
  int _level = 0;
  int _flashIndex = -1; // which button is currently flashing (-1 = none)
  bool _playerTurn = false;
  bool _gameOver = false;
  bool _waiting = true; // waiting before showing the sequence

  @override
  void initState() {
    super.initState();
    _startNextLevel();
  }

  void _startNextLevel() {
    setState(() {
      _level++;
      _playerInput.clear();
      _playerTurn = false;
      _waiting = true;
      // Add a random color to the sequence
      _sequence.add(_rng());
    });
    // Short pause before flashing starts
    Future.delayed(const Duration(milliseconds: 800), _playSequence);
  }

  int _rng() => DateTime.now().microsecondsSinceEpoch % 4;

  Future<void> _playSequence() async {
    if (!mounted) return;
    setState(() => _waiting = false);
    for (final idx in _sequence) {
      if (!mounted) return;
      setState(() => _flashIndex = idx);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() => _flashIndex = -1);
      await Future.delayed(const Duration(milliseconds: 250));
    }
    if (!mounted) return;
    setState(() => _playerTurn = true);
  }

  void _onPlayerTap(int idx) {
    if (!_playerTurn || _gameOver) return;
    setState(() => _flashIndex = idx);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      setState(() => _flashIndex = -1);
    });

    _playerInput.add(idx);
    final step = _playerInput.length - 1;

    if (_playerInput[step] != _sequence[step]) {
      // Wrong!
      setState(() {
        _gameOver = true;
        _playerTurn = false;
      });
      _showGameOverDialog();
      return;
    }

    if (_playerInput.length == _sequence.length) {
      // Correct sequence complete
      setState(() => _playerTurn = false);
      Future.delayed(const Duration(milliseconds: 600), _startNextLevel);
    }
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          '❌ خطأ!',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(color: Colors.redAccent, fontSize: 24),
        ),
        content: Text(
          'وصلت إلى المستوى $_level!\nطول التسلسل: ${_sequence.length}',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(color: Colors.white70, fontSize: 18),
          textDirection: TextDirection.rtl,
        ),
        actions: [
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                'إعادة',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _sequence.clear();
                  _playerInput.clear();
                  _level = 0;
                  _gameOver = false;
                  _flashIndex = -1;
                  _playerTurn = false;
                  _waiting = true;
                });
                _startNextLevel();
              },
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
          'النمط المفقود',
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
            colors: [Color(0xFF1A1A2E), Color(0xFF0D0D20)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Level + status
              Text(
                'المستوى $_level',
                style: GoogleFonts.cairo(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _waiting
                      ? 'استعد...'
                      : _playerTurn
                      ? 'دورك! اضغط التسلسل'
                      : 'شاهد التسلسل...',
                  key: ValueKey('$_waiting$_playerTurn'),
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    color: _playerTurn ? Colors.greenAccent : Colors.white54,
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Spacer(),
              // 4 coloured buttons in 2x2 grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: 4,
                  itemBuilder: (_, i) => _PatternButton(
                    color: _colors[i],
                    label: _labels[i],
                    isFlashing: _flashIndex == i,
                    enabled: _playerTurn,
                    onTap: () => _onPlayerTap(i),
                  ),
                ),
              ),
              const Spacer(),
              // Sequence length indicator
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _sequence.length.clamp(0, 20),
                    (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _playerInput.length
                            ? Colors.greenAccent
                            : Colors.white30,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PatternButton extends StatelessWidget {
  final Color color;
  final String label;
  final bool isFlashing;
  final bool enabled;
  final VoidCallback onTap;

  const _PatternButton({
    required this.color,
    required this.label,
    required this.isFlashing,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isFlashing ? color : color.withAlpha(60),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withAlpha(isFlashing ? 255 : 100),
            width: 2,
          ),
          boxShadow: isFlashing
              ? [
                  BoxShadow(
                    color: color.withAlpha(180),
                    blurRadius: 30,
                    spreadRadius: 6,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: isFlashing ? Colors.white : Colors.white54,
            ),
          ),
        ),
      ),
    );
  }
}
