import 'dart:math';
import 'package:flutter/material.dart';
import '../models/mafia_player.dart';
import 'mafia_voting_screen.dart';

class MafiaMorningScreen extends StatefulWidget {
  final List<MafiaPlayer> players;
  final String nightResultMessage;

  const MafiaMorningScreen({
    super.key,
    required this.players,
    required this.nightResultMessage,
  });

  @override
  State<MafiaMorningScreen> createState() => _MafiaMorningScreenState();
}

class _MafiaMorningScreenState extends State<MafiaMorningScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  // Evaluate the outcome based on the message string passed
  bool get _isKill => widget.nightResultMessage.contains('قتلت');

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
    );

    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    // Start animation immediately upon loading the morning screen
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// Wraps the child in a shake animation if a kill occurred
  Widget _buildShakeAnim(Widget child) {
    if (!_isKill) return child;
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        // High frequency sine wave that decays to 0 as animation completes
        final progress = _animController.value;
        final shake = sin(progress * pi * 15) * 15 * (1 - progress);
        return Transform.translate(offset: Offset(shake, 0), child: child);
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final aliveMafia = widget.players
        .where((p) => p.role == MafiaRole.mafia && !p.isDead)
        .length;
    final aliveCitizens = widget.players
        .where((p) => p.role != MafiaRole.mafia && !p.isDead)
        .length;

    bool gameOver = false;
    String gameOverMsg = '';
    if (aliveMafia == 0) {
      gameOver = true;
      gameOverMsg = '🎉 فاز المواطنون! تم القضاء على جميع المافيا.';
    } else if (aliveMafia >= aliveCitizens) {
      gameOver = true;
      gameOverMsg = '💀 فازت المافيا! لقد سيطروا على القرية.';
    }

    // Dynamic UI based on outcome
    final bgColor = _isKill
        ? Colors.red.shade900.withAlpha(50)
        : Colors.green.shade900.withAlpha(50);
    final iconData = _isKill ? Icons.dangerous : Icons.shield;
    final iconColor = _isKill ? Colors.red : Colors.green;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('إشراق الصباح'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: _isKill ? Colors.red.shade900 : null,
      ),
      body: Container(
        color: bgColor,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.wb_sunny, size: 80, color: const Color(0xFFFF7A85)), // Coral
                const SizedBox(height: 16),

                // Animated Reveal Section using Transform.scale and AnimatedOpacity
                AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 1500),
                  child: ScaleTransition(
                    scale: _scaleAnim,
                    child: _buildShakeAnim(
                      Column(
                        children: [
                          Icon(iconData, size: 100, color: iconColor),
                          const SizedBox(height: 24),
                          // Dramatic slow reveal for the victim's name
                          FadeTransition(
                            opacity: _fadeAnim,
                            child: Text(
                              widget.nightResultMessage,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: _isKill
                                    ? Colors.red.shade200
                                    : Colors.green.shade200,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withAlpha(150),
                                    blurRadius: 10,
                                    offset: const Offset(2, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // Game Over or Continue options
                if (gameOver) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: aliveMafia == 0
                          ? Colors.green.shade900
                          : Colors.red.shade900,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      gameOverMsg,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 22,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.home),
                    label: const Text('العودة للرئيسية'),
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                  ),
                ] else ...[
                  // Delay button visibility slightly to force users to watch the animation
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      children: [
                        const Text(
                          'حان وقت النقاش والتصويت!\n(يتم الإعدام خارج التطبيق، وسجل النتيجة في اللوحة القادمة)',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MafiaVotingScreen(
                                    players: widget.players,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.how_to_vote),
                            label: const Text(
                              'بدء التصويت للإعدام',
                              style: TextStyle(fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
