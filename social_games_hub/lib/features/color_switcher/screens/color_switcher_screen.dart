import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Liquid Glass Palette ───────────────────────────────────────────────────
const _kNeonTeal = Color(0xFF2DD4BF);
const _kNeonPurple = Color(0xFFC084FC);
const _kNeonCoral = Color(0xFFFF7A85);
const _kNeonMagenta = Color(0xFFFF00FF);
const _gameColors = [_kNeonTeal, _kNeonPurple, _kNeonCoral, _kNeonMagenta];

// ─── Physics ──────────────────────────────────────────────────────────────────
const double _gravity = 1800.0; // px / s²
const double _jumpVelocity = -620.0; // px / s (upward)
const double _ballRadius = 14.0;

// ─── Obstacle settings ───────────────────────────────────────────────────────
const double _obstacleGap = 320.0; 
const double _circleObstacleRadius = 100.0;
const double _squareObstacleSize = 180.0;
const double _segmentThickness = 12.0;
const double _switcherSize = 24.0;

// ─── Data models ──────────────────────────────────────────────────────────────
enum ObstacleType { circle, square }

class Obstacle {
  final ObstacleType type;
  double y; 
  final double rotationOffset; 
  bool scored;

  Obstacle({
    required this.type,
    required this.y,
    required this.rotationOffset,
    this.scored = false,
  });
}

class ColorSwitcherItem {
  double y;
  bool collected;
  ColorSwitcherItem({required this.y, this.collected = false});
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  COLOR SWITCHER SCREEN
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class ColorSwitcherScreen extends StatefulWidget {
  const ColorSwitcherScreen({super.key});

  @override
  State<ColorSwitcherScreen> createState() => _ColorSwitcherScreenState();
}

class _ColorSwitcherScreenState extends State<ColorSwitcherScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _gameLoopController;
  late AnimationController _pulseController;

  final _random = Random();
  double _ballY = 0; 
  double _ballVelocity = 0; 
  int _ballColorIndex = 0;
  int _score = 0;
  bool _started = false;
  bool _gameOver = false;

  final List<Obstacle> _obstacles = [];
  final List<ColorSwitcherItem> _switchers = [];

  double _cameraY = 0; 
  double _screenH = 0;
  double _screenW = 0;

  DateTime _lastFrame = DateTime.now();

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _gameLoopController = AnimationController(
      vsync: this,
      duration: const Duration(days: 365), 
    )..addListener(_gameLoop);

    _initGame();
  }

  void _initGame() {
    _ballY = 0;
    _ballVelocity = 0;
    _ballColorIndex = _random.nextInt(_gameColors.length);
    _score = 0;
    _started = false;
    _gameOver = false;
    _cameraY = 0;
    _obstacles.clear();
    _switchers.clear();
    _lastFrame = DateTime.now();

    for (int i = 1; i <= 6; i++) {
      _spawnObstacle(i * _obstacleGap);
      if (i > 0) {
        _switchers.add(
          ColorSwitcherItem(y: i * _obstacleGap - _obstacleGap / 2),
        );
      }
    }
  }

  void _spawnObstacle(double y) {
    _obstacles.add(Obstacle(
      type: _obstacles.length.isEven ? ObstacleType.circle : ObstacleType.square,
      y: y,
      rotationOffset: _random.nextDouble() * 2 * pi,
    ));
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _gameLoopController.dispose();
    super.dispose();
  }

  void _gameLoop() {
    if (_gameOver || !_started || !mounted) return;

    final now = DateTime.now();
    final dt = (now.difference(_lastFrame).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _lastFrame = now;

    setState(() {
      _ballVelocity += _gravity * dt;
      _ballY -= _ballVelocity * dt; 

      final targetCamera = _ballY - _screenH * 0.65;
      _cameraY += (targetCamera - _cameraY) * 0.08;

      final highestObstacleY =
          _obstacles.isEmpty ? 0.0 : _obstacles.map((o) => o.y).reduce(max);
      if (_ballY + _screenH > highestObstacleY - _obstacleGap) {
        final newY = highestObstacleY + _obstacleGap;
        _spawnObstacle(newY);
        _switchers.add(ColorSwitcherItem(y: newY - _obstacleGap / 2));
      }

      _obstacles.removeWhere((o) => o.y < _cameraY - _obstacleGap);
      _switchers.removeWhere((s) => s.y < _cameraY - _obstacleGap);

      if (_ballY < _cameraY - _ballRadius * 2) {
        _triggerGameOver();
        return;
      }

      final rotation = _rotationController.value * 2 * pi;

      for (final obstacle in _obstacles) {
        final screenBallY = _worldToScreen(obstacle.y);
        final ballScreenY = _worldToScreen(_ballY);
        final dy = ballScreenY - screenBallY;

        if (obstacle.type == ObstacleType.circle) {
          final dist = sqrt(dy * dy); 
          final outerR = _circleObstacleRadius;
          final innerR = outerR - _segmentThickness;

          if (dist > innerR - _ballRadius && dist < outerR + _ballRadius) {
            final angle =
                (atan2(-dy, 0) - rotation - obstacle.rotationOffset) % (2 * pi);
            final segIndex = (angle / (pi / 2)).floor() % 4;
            if (segIndex != _ballColorIndex) {
              _triggerGameOver();
              return;
            }
          }

          if (!obstacle.scored && _ballY > obstacle.y) {
            obstacle.scored = true;
            _score++;
          }
        } else {
          final halfSize = _squareObstacleSize / 2;
          final ballScreenYPos = _worldToScreen(_ballY);
          final obstScreenY = _worldToScreen(obstacle.y);
          final relY = ballScreenYPos - obstScreenY;
          const relX = 0.0; 

          final angle = rotation + obstacle.rotationOffset;
          final cosA = cos(-angle);
          final sinA = sin(-angle);
          final localX = relX * cosA - relY * sinA;
          final localY = relX * sinA + relY * cosA;

          final absX = localX.abs();
          final absY = localY.abs();
          final innerHalf = halfSize - _segmentThickness;

          final nearEdge = (absX > innerHalf - _ballRadius &&
                  absX < halfSize + _ballRadius) ||
              (absY > innerHalf - _ballRadius &&
                  absY < halfSize + _ballRadius);
          final insideOuter =
              absX < halfSize + _ballRadius && absY < halfSize + _ballRadius;

          if (nearEdge && insideOuter) {
            int segIndex;
            if (localY <= -localX.abs()) {
              segIndex = 0; 
            } else if (localX >= localY.abs()) {
              segIndex = 1; 
            } else if (localY >= localX.abs()) {
              segIndex = 2; 
            } else {
              segIndex = 3; 
            }

            if (segIndex != _ballColorIndex) {
              _triggerGameOver();
              return;
            }
          }

          if (!obstacle.scored && _ballY > obstacle.y) {
            obstacle.scored = true;
            _score++;
          }
        }
      }

      for (final sw in _switchers) {
        if (sw.collected) continue;
        final dist = (_ballY - sw.y).abs();
        if (dist < _switcherSize + _ballRadius) {
          sw.collected = true;
          int newIndex;
          do {
            newIndex = _random.nextInt(_gameColors.length);
          } while (newIndex == _ballColorIndex);
          _ballColorIndex = newIndex;
        }
      }
    });
  }

  double _worldToScreen(double worldY) {
    return _screenH - (worldY - _cameraY);
  }

  void _triggerGameOver() {
    _gameOver = true;
    _gameLoopController.stop();
  }

  void _onTap() {
    if (_gameOver) return;
    if (!_started) {
      _started = true;
      _lastFrame = DateTime.now();
      _gameLoopController.forward();
    }
    setState(() {
      _ballVelocity = _jumpVelocity;
    });
  }

  void _restart() {
    setState(() {
      _initGame();
      _gameLoopController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Color Switcher',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          _screenH = constraints.maxHeight;
          _screenW = constraints.maxWidth;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _onTap,
            child: Stack(
              children: [
                // ── Liquid Glass Background ──────────────────────────────
                Container(color: const Color(0xFF1E293B)), // Deep Blue/Grey base
                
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
                  bottom: 100,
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
                Positioned(
                  top: _screenH * 0.4,
                  left: _screenW * 0.2,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _kNeonCoral.withAlpha(60),
                    ),
                  ),
                ),
                
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 30.0, sigmaY: 30.0),
                  child: Container(color: Colors.transparent),
                ),

                // ── Game canvas ──────────────────────────────────────────
                AnimatedBuilder(
                  animation: Listenable.merge([_rotationController, _pulseController]),
                  builder: (context, _) {
                    return CustomPaint(
                      size: Size(_screenW, _screenH),
                      painter: _GamePainter(
                        obstacles: _obstacles,
                        switchers: _switchers,
                        ballY: _ballY,
                        ballColorIndex: _ballColorIndex,
                        cameraY: _cameraY,
                        rotation: _rotationController.value * 2 * pi,
                        pulse: _pulseController.value,
                        screenW: _screenW,
                        screenH: _screenH,
                      ),
                    );
                  },
                ),

                // ── Score Overlay ───────────────────────────────────────
                SafeArea(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(25),
                          borderRadius: BorderRadius.circular(35),
                          border: Border.all(color: Colors.white.withAlpha(60), width: 0.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(20),
                              blurRadius: 15,
                              spreadRadius: 5,
                            )
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(35),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                            child: Text(
                              '$_score',
                              style: GoogleFonts.orbitron(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: _gameColors[_ballColorIndex].withAlpha(200),
                                    blurRadius: 15,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Tap to start ─────────────────────────────────────────
                if (!_started && !_gameOver)
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 150),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(35),
                            color: Colors.white.withAlpha(20),
                            border: Border.all(color: Colors.white.withAlpha(40), width: 0.5),
                          ),
                          child: Text(
                            'TAP TO PLAY',
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ── Game Over overlay ────────────────────────────────────
                if (_gameOver) _buildGameOverOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black.withAlpha(120),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(35),
            color: Colors.white.withAlpha(30),
            border: Border.all(color: Colors.white.withAlpha(80), width: 0.5),
            boxShadow: [
              BoxShadow(
                color: _kNeonCoral.withAlpha(40),
                blurRadius: 30,
                spreadRadius: 10,
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'GAME OVER',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(color: _kNeonCoral.withAlpha(200), blurRadius: 20),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Score: $_score',
                      style: GoogleFonts.cairo(
                        color: Colors.white70,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 32),
                    GestureDetector(
                      onTap: _restart,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(40),
                          border: Border.all(color: Colors.white.withAlpha(100), width: 0.5),
                          gradient: LinearGradient(
                            colors: [
                              _kNeonTeal.withAlpha(180),
                              _kNeonPurple.withAlpha(180),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _kNeonTeal.withAlpha(100),
                              blurRadius: 20,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  GAME PAINTER
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class _GamePainter extends CustomPainter {
  final List<Obstacle> obstacles;
  final List<ColorSwitcherItem> switchers;
  final double ballY;
  final int ballColorIndex;
  final double cameraY;
  final double rotation;
  final double pulse;
  final double screenW;
  final double screenH;

  _GamePainter({
    required this.obstacles,
    required this.switchers,
    required this.ballY,
    required this.ballColorIndex,
    required this.cameraY,
    required this.rotation,
    required this.pulse,
    required this.screenW,
    required this.screenH,
  });

  double _toScreenY(double worldY) => screenH - (worldY - cameraY);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    for (final obs in obstacles) {
      final sy = _toScreenY(obs.y);
      if (sy < -200 || sy > screenH + 200) continue;

      canvas.save();
      canvas.translate(centerX, sy);
      canvas.rotate(rotation + obs.rotationOffset);

      if (obs.type == ObstacleType.circle) {
        _drawCircleObstacle(canvas);
      } else {
        _drawSquareObstacle(canvas);
      }

      canvas.restore();
    }

    for (final sw in switchers) {
      if (sw.collected) continue;
      final sy = _toScreenY(sw.y);
      if (sy < -50 || sy > screenH + 50) continue;

      canvas.save();
      canvas.translate(centerX, sy);
      canvas.rotate(rotation * 2); 
      _drawColorSwitcherItem(canvas);
      canvas.restore();
    }

    final ballScreenY = _toScreenY(ballY);
    final ballColor = _gameColors[ballColorIndex];

    // Glow aura
    canvas.drawCircle(
      Offset(centerX, ballScreenY),
      _ballRadius + 18 + (pulse * 4),
      Paint()
        ..color = ballColor.withAlpha(90)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );

    // Liquid surface
    canvas.drawCircle(
      Offset(centerX, ballScreenY),
      _ballRadius + 4,
      Paint()
        ..color = ballColor.withAlpha(180)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Solid core
    canvas.drawCircle(
      Offset(centerX, ballScreenY),
      _ballRadius,
      Paint()..color = ballColor,
    );
    
    // Core specular highlight
    canvas.drawCircle(
      Offset(centerX - 4, ballScreenY - 4),
      _ballRadius * 0.3,
      Paint()..color = Colors.white.withAlpha(220),
    );
  }

  void _drawCircleObstacle(Canvas canvas) {
    final outerR = _circleObstacleRadius;
    final innerR = outerR - _segmentThickness;
    final r = (outerR + innerR) / 2;

    // Glassy track base
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = Colors.white.withAlpha(20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _segmentThickness + 8
    );

    for (int i = 0; i < 4; i++) {
      final startAngle = i * pi / 2;
      const sweepAngle = pi / 2 - 0.12; 
      final color = _gameColors[i];

      // Neon Glow
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: r),
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = color.withAlpha(100)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _segmentThickness + 10
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );

      // Core segment
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: r),
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = color.withAlpha(220)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _segmentThickness * 0.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawSquareObstacle(Canvas canvas) {
    final half = _squareObstacleSize / 2;

    final sides = [
      [Offset(-half, -half), Offset(half, -half)], 
      [Offset(half, -half), Offset(half, half)], 
      [Offset(half, half), Offset(-half, half)], 
      [Offset(-half, half), Offset(-half, -half)], 
    ];

    // Glassy track base
    final trackPath = Path()..addPolygon([
      Offset(-half, -half), Offset(half, -half), Offset(half, half), Offset(-half, half)
    ], true);
    canvas.drawPath(trackPath, Paint()
      ..color = Colors.white.withAlpha(20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _segmentThickness + 8
    );

    for (int i = 0; i < 4; i++) {
      final color = _gameColors[i];
      
      // Glow
      canvas.drawLine(
        sides[i][0],
        sides[i][1],
        Paint()
          ..color = color.withAlpha(100)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _segmentThickness + 10
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );

      // Core line
      canvas.drawLine(
        sides[i][0],
        sides[i][1],
        Paint()
          ..color = color.withAlpha(220)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _segmentThickness * 0.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawColorSwitcherItem(Canvas canvas) {
    final s = _switcherSize;
    for (int i = 0; i < 4; i++) {
      final angle = i * pi / 2;
      final path = Path()
        ..moveTo(0, 0)
        ..lineTo(cos(angle) * s, sin(angle) * s)
        ..lineTo(cos(angle + pi / 2) * s, sin(angle + pi / 2) * s)
        ..close();
        
      // Glow
      canvas.drawPath(
        path,
        Paint()
          ..color = _gameColors[i].withAlpha(100)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      
      // Core
      canvas.drawPath(path, Paint()..color = _gameColors[i].withAlpha(200));
    }

    // Specular center
    canvas.drawCircle(
      Offset.zero,
      6,
      Paint()..color = Colors.white,
    );
    // Specular glow
    canvas.drawCircle(
      Offset.zero,
      6,
      Paint()
        ..color = Colors.white.withAlpha(50)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
  }

  @override
  bool shouldRepaint(_GamePainter old) => true;
}
