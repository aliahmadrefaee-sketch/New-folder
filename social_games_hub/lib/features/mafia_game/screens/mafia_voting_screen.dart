import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/mafia_player.dart';
import 'mafia_night_screen.dart';

// ─── Liquid Glass Palette ────────────────────────────────────────────────────
const _kNeonPink   = Color(0xFFFF2D87);
const _kNeonCoral  = Color(0xFFFF7A5C);
const _kNeonCyan   = Color(0xFF00F5FF);
const _kNeonPurple = Color(0xFFC084FC);
const _kDeepBg     = Color(0xFF0A0F1E);

class MafiaVotingScreen extends StatefulWidget {
  final List<MafiaPlayer> players;

  const MafiaVotingScreen({super.key, required this.players});

  @override
  State<MafiaVotingScreen> createState() => _MafiaVotingScreenState();
}

class _MafiaVotingScreenState extends State<MafiaVotingScreen>
    with SingleTickerProviderStateMixin {
  // ── Vote tallies (player → count) ──────────────────────────────────────────
  final Map<MafiaPlayer, int> _votes = {};

  MafiaPlayer? _selectedVictim;
  bool _isExecuted = false;
  bool _isTie      = false;
  bool _isSkipped  = false;

  late AnimationController _animController;
  late Animation<double>   _scaleAnim;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    for (var p in widget.players.where((p) => !p.isDead)) {
      _votes[p] = 0;
    }

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _scaleAnim = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.65, curve: Curves.elasticOut),
      ),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ── Vote helpers ────────────────────────────────────────────────────────────
  void _incrementVote(MafiaPlayer player) =>
      setState(() => _votes[player] = (_votes[player] ?? 0) + 1);

  void _decrementVote(MafiaPlayer player) => setState(() {
        if ((_votes[player] ?? 0) > 0) {
          _votes[player] = (_votes[player] ?? 0) - 1;
        }
      });

  bool get _hasAnyVotes => _votes.values.any((v) => v > 0);

  void _confirmExecution() {
    int maxVotes = 0;
    List<MafiaPlayer> topVoted = [];

    _votes.forEach((player, votes) {
      if (votes > maxVotes) {
        maxVotes = votes;
        topVoted = [player];
      } else if (votes == maxVotes && votes > 0) {
        topVoted.add(player);
      }
    });

    setState(() {
      if (topVoted.length == 1) {
        _selectedVictim = topVoted.first;
        _selectedVictim!.isDead = true;
        _isExecuted = true;
        _isTie      = false;
      } else {
        _isTie      = true;
        _isExecuted = true;
      }
    });
    _animController.forward(from: 0.0);
  }

  void _skipVoting() {
    setState(() {
      _isSkipped  = true;
      _isTie      = false;
      _isExecuted = true;
    });
    _animController.forward(from: 0.0);
  }

  bool get _isMafia => _selectedVictim?.role == MafiaRole.mafia;

  bool get _checkGameOver {
    final aliveMafia    = widget.players.where((p) => p.role == MafiaRole.mafia && !p.isDead).length;
    final aliveCitizens = widget.players.where((p) => p.role != MafiaRole.mafia && !p.isDead).length;
    return aliveMafia == 0 || aliveMafia >= aliveCitizens;
  }

  String get _gameOverMessage {
    final aliveMafia = widget.players.where((p) => p.role == MafiaRole.mafia && !p.isDead).length;
    return aliveMafia == 0
        ? '🎉 فاز المواطنون! تم إعدام آخر مافيا.'
        : '💀 فازت المافيا! لقد سيطروا على القرية.';
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_isExecuted) return _buildResultScreen();

    final alivePlayers = widget.players.where((p) => !p.isDead).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'التصويت للإعدام',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Colors.white),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // ── Dark liquid background ──────────────────────────────────────
          Container(color: _kDeepBg),
          Positioned(
            top: -100,
            left: -80,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonPink.withAlpha(50),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -100,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonCoral.withAlpha(45),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.45,
            left: 0,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonPurple.withAlpha(35),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
            child: Container(color: Colors.transparent),
          ),

          // ── Content ─────────────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildSubtitle('من هو المشتبه به؟ أحضروا أصواتكم'),
                  const SizedBox(height: 16),

                  // ── Player vote list ──────────────────────────────────
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: alivePlayers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final player      = alivePlayers[index];
                        final playerVotes = _votes[player] ?? 0;
                        final isSuspected = playerVotes > 0;

                        return _buildPlayerVoteCard(player, playerVotes, isSuspected);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Action buttons ────────────────────────────────────
                  Row(
                    children: [
                      // Skip button
                      Expanded(
                        child: _buildGlassButton(
                          label: 'إلغاء',
                          icon: Icons.skip_next_rounded,
                          onPressed: _skipVoting,
                          gradient: [Colors.white.withAlpha(20), Colors.white.withAlpha(10)],
                          textColor: Colors.white70,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Execute button
                      Expanded(
                        flex: 2,
                        child: _buildGlassButton(
                          label: 'تنفيذ الإعدام',
                          icon: FontAwesomeIcons.skull,
                          onPressed: _hasAnyVotes ? _confirmExecution : null,
                          gradient: _hasAnyVotes
                              ? [_kNeonPink, _kNeonCoral]
                              : [Colors.grey.shade800, Colors.grey.shade700],
                          textColor: Colors.white,
                          glowColor: _hasAnyVotes ? _kNeonPink : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle(String text) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlpha(30)),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerVoteCard(MafiaPlayer player, int playerVotes, bool isSuspected) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isSuspected ? _kNeonPink.withAlpha(180) : Colors.white.withAlpha(25),
          width: isSuspected ? 1.5 : 0.8,
        ),
        boxShadow: isSuspected
            ? [
                BoxShadow(
                  color: _kNeonPink.withAlpha(70),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                // Avatar
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isSuspected
                        ? const LinearGradient(
                            colors: [_kNeonPink, _kNeonCoral],
                          )
                        : null,
                    border: isSuspected
                        ? null
                        : Border.all(color: Colors.white.withAlpha(60)),
                  ),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFF1A1F33),
                    child: Icon(
                      FontAwesomeIcons.solidUser,
                      color: isSuspected ? Colors.white : Colors.white54,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Name & vote badge
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        player.name,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isSuspected ? Colors.white : Colors.white70,
                          shadows: isSuspected
                              ? [Shadow(color: _kNeonPink.withAlpha(150), blurRadius: 8)]
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(80),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withAlpha(20)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.how_to_vote_rounded,
                              size: 14,
                              color: isSuspected ? _kNeonPink : Colors.grey,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '$playerVotes',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: isSuspected ? _kNeonPink : Colors.grey,
                                shadows: isSuspected
                                    ? [Shadow(color: _kNeonPink.withAlpha(180), blurRadius: 8)]
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // +/- buttons
                Row(
                  children: [
                    _voteButton(
                      icon: Icons.add_rounded,
                      color: isSuspected ? _kNeonPink : Colors.white.withAlpha(60),
                      onTap: () => _incrementVote(player),
                    ),
                    const SizedBox(width: 4),
                    _voteButton(
                      icon: Icons.remove_rounded,
                      color: Colors.white.withAlpha(30),
                      onTap: () => _decrementVote(player),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _voteButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withAlpha(180),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildGlassButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    required List<Color> gradient,
    required Color textColor,
    Color? glowColor,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(colors: gradient),
          boxShadow: glowColor != null
              ? [BoxShadow(color: glowColor.withAlpha(130), blurRadius: 18, spreadRadius: 2)]
              : null,
          border: Border.all(color: Colors.white.withAlpha(30), width: 0.8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Execution Result Screen ──────────────────────────────────────────────────
  Widget _buildResultScreen() {
    final bool noExecution = _isTie || _isSkipped;

    final List<Color> bgGradient;
    final IconData iconData;
    final Color accentColor;
    final String headline;
    final String subtext;

    if (noExecution) {
      bgGradient  = [const Color(0xFF0D1B3E), const Color(0xFF162040)];
      iconData    = Icons.balance_rounded;
      accentColor = _kNeonCyan;
      headline    = _isSkipped ? 'تم تخطي التصويت!' : 'القرية منقسمة!';
      subtext     = _isSkipped ? 'لا أحد يتهم أحداً' : 'لن يُعدم أحد اليوم';
    } else if (_isMafia) {
      bgGradient  = [const Color(0xFF001A12), const Color(0xFF00261A)];
      iconData    = Icons.emoji_events_rounded;
      accentColor = _kNeonCyan;
      headline    = 'تم إعدام ${_selectedVictim!.name}!';
      subtext     = 'نصر عظيم! لقد تخلصتم من أحد المافيا 🟢';
    } else {
      bgGradient  = [const Color(0xFF1A0011), const Color(0xFF260018)];
      iconData    = Icons.error_outline_rounded;
      accentColor = _kNeonPink;
      headline    = 'تم إعدام ${_selectedVictim!.name}!';
      subtext     = 'خطأ مأساوي... لقد أعدمتم شخصاً بريئاً 🔴';
    }

    final gameOver = _checkGameOver;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: bgGradient,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Orbs
          Positioned(
            top: -100,
            left: -80,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withAlpha(45),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -100,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kNeonPurple.withAlpha(35),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
            child: Container(color: Colors.transparent),
          ),

          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated icon
                    ScaleTransition(
                      scale: _scaleAnim,
                      child: Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: noExecution
                                ? [_kNeonCyan.withAlpha(80), _kNeonPurple.withAlpha(80)]
                                : _isMafia
                                    ? [_kNeonCyan.withAlpha(80), Colors.teal.withAlpha(80)]
                                    : [_kNeonPink.withAlpha(80), _kNeonCoral.withAlpha(80)],
                          ),
                          border: Border.all(color: accentColor.withAlpha(150), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withAlpha(120),
                              blurRadius: 40,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        child: Icon(iconData, size: 80, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Headline + subtext
                    AnimatedOpacity(
                      opacity: _isExecuted ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 900),
                      child: Column(
                        children: [
                          Text(
                            headline,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              shadows: [
                                Shadow(color: accentColor.withAlpha(170), blurRadius: 12)
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          FadeTransition(
                            opacity: _fadeAnim,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(14),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                        color: accentColor.withAlpha(80), width: 0.8),
                                  ),
                                  child: Text(
                                    subtext,
                                    textAlign: TextAlign.center,
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: accentColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 56),

                    // Navigation
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: gameOver
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Game over banner
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: BackdropFilter(
                                    filter:
                                        ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                    child: Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: _isMafia
                                              ? [
                                                  _kNeonCyan.withAlpha(30),
                                                  Colors.teal.withAlpha(30)
                                                ]
                                              : [
                                                  _kNeonPink.withAlpha(30),
                                                  _kNeonCoral.withAlpha(30)
                                                ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: (_isMafia ? _kNeonCyan : _kNeonPink)
                                              .withAlpha(120),
                                        ),
                                      ),
                                      child: Text(
                                        _gameOverMessage,
                                        textAlign: TextAlign.center,
                                        textDirection: TextDirection.rtl,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                _buildNavButton(
                                  label: 'العودة للرئيسية',
                                  gradient: [_kNeonPurple, const Color(0xFF9333EA)],
                                  onPressed: () =>
                                      Navigator.of(context).popUntil((r) => r.isFirst),
                                ),
                              ],
                            )
                          : _buildNavButton(
                              label: 'بدء الليل التالي',
                              gradient: [_kNeonPink, _kNeonCoral],
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MafiaNightScreen(players: widget.players),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton({
    required String label,
    required List<Color> gradient,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: gradient),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withAlpha(120),
              blurRadius: 18,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
