import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Simple Brick-Breaker game using CustomPainter + periodic timer.
class BrickBreakerScreen extends StatefulWidget {
  const BrickBreakerScreen({super.key});

  @override
  State<BrickBreakerScreen> createState() => _BrickBreakerScreenState();
}

class _BrickBreakerScreenState extends State<BrickBreakerScreen> {
  // ── Game-world dimensions (logical units 0..1) ──────────────────
  static const double _paddleW = 0.22;
  static const double _paddleH = 0.025;
  static const double _ballR = 0.018;
  static const int _cols = 7;
  static const int _rows = 6;

  double _paddleX = 0.5 - _paddleW / 2;
  double _ballX = 0.5;
  double _ballY = 0.65;
  double _velX = 0.006;
  double _velY = -0.008;

  late List<List<bool>> _bricks;
  int _score = 0;
  int _lives = 3;
  bool _running = false;
  bool _gameOver = false;
  bool _won = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    _paddleX = 0.5 - _paddleW / 2;
    _ballX = 0.5;
    _ballY = 0.65;
    _velX = 0.006;
    _velY = -0.008;
    _bricks = List.generate(_rows, (_) => List.filled(_cols, true));
    _score = 0;
    _lives = 3;
    _running = false;
    _gameOver = false;
    _won = false;
    _ticker?.cancel();
  }

  void _startGame() {
    if (_running) return;
    setState(() => _running = true);
    _ticker = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  void _tick() {
    if (!mounted || _gameOver || _won) return;
    setState(() {
      _ballX += _velX;
      _ballY += _velY;

      // Wall collisions (left/right)
      if (_ballX - _ballR <= 0) {
        _ballX = _ballR;
        _velX = _velX.abs();
      }
      if (_ballX + _ballR >= 1) {
        _ballX = 1 - _ballR;
        _velX = -_velX.abs();
      }

      // Ceiling
      if (_ballY - _ballR <= 0) {
        _ballY = _ballR;
        _velY = _velY.abs();
      }

      // Paddle collision (paddle at y = 0.88)
      const paddleY = 0.88;
      if (_ballY + _ballR >= paddleY &&
          _ballY + _ballR <= paddleY + _paddleH + 0.01 &&
          _ballX >= _paddleX &&
          _ballX <= _paddleX + _paddleW) {
        _ballY = paddleY - _ballR;
        _velY = -_velY.abs();
        // Add slight angle depending on where ball hits paddle
        final hitPos = (_ballX - _paddleX) / _paddleW; // 0..1
        _velX = (hitPos - 0.5) * 0.018;
      }

      // Brick collisions
      const brickTop = 0.08;
      const brickH = 0.07;
      final brickW = 1.0 / _cols;
      for (int r = 0; r < _rows; r++) {
        for (int c = 0; c < _cols; c++) {
          if (!_bricks[r][c]) continue;
          final bx = c * brickW;
          final by = brickTop + r * brickH;
          if (_ballX + _ballR > bx &&
              _ballX - _ballR < bx + brickW &&
              _ballY + _ballR > by &&
              _ballY - _ballR < by + brickH) {
            _bricks[r][c] = false;
            _score += 10;
            _velY = -_velY;
          }
        }
      }

      // Ball falls off bottom
      if (_ballY - _ballR > 1) {
        _lives--;
        if (_lives <= 0) {
          _gameOver = true;
          _running = false;
          _ticker?.cancel();
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _showEndDialog(false),
          );
        } else {
          _ballX = _paddleX + _paddleW / 2;
          _ballY = 0.65;
          _velX = 0.006;
          _velY = -0.008;
          _running = false;
          _ticker?.cancel();
        }
      }

      // Win check
      if (_bricks.every((row) => row.every((b) => !b))) {
        _won = true;
        _running = false;
        _ticker?.cancel();
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _showEndDialog(true),
        );
      }
    });
  }

  void _showEndDialog(bool won) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0A0A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          won ? '🏆 فزت!' : '💀 انتهت اللعبة',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(
            color: won ? Colors.cyanAccent : Colors.redAccent,
            fontSize: 22,
          ),
        ),
        content: Text(
          'النقاط: $_score',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(color: Colors.white70, fontSize: 18),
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
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                setState(() => _resetGame());
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'الكرة المرتدة',
          style: GoogleFonts.orbitron(color: Colors.cyanAccent, fontSize: 16),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.cyanAccent),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF000010), Color(0xFF0A0A2A), Color(0xFF000010)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Score & Lives
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'النقاط: $_score',
                      style: GoogleFonts.orbitron(
                        color: Colors.cyanAccent,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      children: List.generate(
                        3,
                        (i) => Icon(
                          i < _lives
                              ? Icons.favorite_rounded
                              : Icons.favorite_border,
                          color: Colors.pinkAccent,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Game board
              Expanded(
                child: GestureDetector(
                  onHorizontalDragUpdate: (d) {
                    if (!_running) _startGame();
                    setState(() {
                      final size = MediaQuery.of(context).size;
                      _paddleX += d.delta.dx / size.width;
                      _paddleX = _paddleX.clamp(0.0, 1.0 - _paddleW);
                    });
                  },
                  onTapDown: (_) => _startGame(),
                  child: LayoutBuilder(
                    builder: (_, constraints) {
                      return CustomPaint(
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                        painter: _BrickPainter(
                          paddleX: _paddleX,
                          ballX: _ballX,
                          ballY: _ballY,
                          bricks: _bricks,
                          running: _running,
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (!_running && !_gameOver && !_won)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    'اسحب أو اضغط للبدء',
                    style: GoogleFonts.orbitron(
                      color: Colors.cyanAccent.withAlpha(180),
                      fontSize: 14,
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

class _BrickPainter extends CustomPainter {
  final double paddleX;
  final double ballX;
  final double ballY;
  final List<List<bool>> bricks;
  final bool running;

  static const int _cols = 7;
  static const int _rows = 6;
  static const double _paddleW = 0.22;
  static const double _paddleH = 0.025;
  static const double _ballR = 0.018;
  static const double _brickTop = 0.08;
  static const double _brickH = 0.07;
  static const double _brickGap = 0.008;
  static const double _paddleYOffset = 0.88;

  // Neon brick colors per row
  static const _rowColors = [
    Color(0xFFFF0080), // hot pink
    Color(0xFFFF4500), // orange-red
    Color(0xFFFFD700), // gold
    Color(0xFF00FF88), // neon green
    Color(0xFF00CFFF), // cyan
    Color(0xFFBB00FF), // purple
  ];

  _BrickPainter({
    required this.paddleX,
    required this.ballX,
    required this.ballY,
    required this.bricks,
    required this.running,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final brickW = w / _cols;
    final brickHpx = h * _brickH;

    // Draw bricks
    for (int r = 0; r < _rows; r++) {
      for (int c = 0; c < _cols; c++) {
        if (!bricks[r][c]) continue;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            c * brickW + _brickGap * w / 2,
            (_brickTop + r * _brickH) * h + _brickGap * h / 2,
            brickW - _brickGap * w,
            brickHpx - _brickGap * h,
          ),
          const Radius.circular(6),
        );
        // Neon fill
        canvas.drawRRect(rect, Paint()..color = _rowColors[r].withAlpha(70));
        // Neon border
        canvas.drawRRect(
          rect,
          Paint()
            ..color = _rowColors[r]
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        // Glow
        canvas.drawRRect(
          rect,
          Paint()
            ..color = _rowColors[r].withAlpha(40)
            ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6),
        );
      }
    }

    // Draw paddle
    final paddlePaint = Paint()
      ..shader = LinearGradient(colors: [Colors.cyanAccent, Colors.blueAccent])
          .createShader(
            Rect.fromLTWH(
              paddleX * w,
              _paddleYOffset * h,
              _paddleW * w,
              _paddleH * h,
            ),
          );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          paddleX * w,
          _paddleYOffset * h,
          _paddleW * w,
          _paddleH * h,
        ),
        const Radius.circular(8),
      ),
      paddlePaint,
    );
    // Paddle glow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          paddleX * w,
          _paddleYOffset * h,
          _paddleW * w,
          _paddleH * h,
        ),
        const Radius.circular(8),
      ),
      Paint()
        ..color = Colors.cyanAccent.withAlpha(80)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10),
    );

    // Draw ball
    canvas.drawCircle(
      Offset(ballX * w, ballY * h),
      _ballR * w,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(ballX * w, ballY * h),
      _ballR * w,
      Paint()
        ..color = Colors.cyanAccent.withAlpha(180)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 12),
    );
  }

  @override
  bool shouldRepaint(_BrickPainter old) => true;
}
