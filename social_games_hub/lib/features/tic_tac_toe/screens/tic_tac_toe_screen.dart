import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  static const _empty = '';
  late List<String> _board;
  String _currentPlayer = 'X';
  String? _winner;
  bool _isDraw = false;
  int _scoreX = 0;
  int _scoreO = 0;
  List<int> _winningLine = [];

  @override
  void initState() {
    super.initState();
    _board = List.filled(9, _empty);
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _resetBoard() {
    setState(() {
      _board = List.filled(9, _empty);
      _winner = null;
      _isDraw = false;
      _winningLine = [];
    });
  }

  void _onCellTap(int index) {
    if (_board[index] != _empty || _winner != null || _isDraw) return;

    setState(() {
      _board[index] = _currentPlayer;
      _winner = _checkWinner();
      if (_winner != null) {
        if (_winner == 'X') _scoreX++;
        if (_winner == 'O') _scoreO++;
      } else if (!_board.contains(_empty)) {
        _isDraw = true;
      } else {
        _currentPlayer = _currentPlayer == 'X' ? 'O' : 'X';
      }
    });
  }

  String? _checkWinner() {
    const lines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // cols
      [0, 4, 8], [2, 4, 6], // diagonals
    ];
    for (final line in lines) {
      final a = _board[line[0]];
      if (a != _empty && a == _board[line[1]] && a == _board[line[2]]) {
        _winningLine = line;
        return a;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final statusText = _winner != null
        ? 'اللاعب $_winner يفوز! 🎉'
        : _isDraw
        ? 'تعادل! 🤝'
        : 'دور اللاعب $_currentPlayer';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'X O',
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4B0082), Color(0xFF1A0030), Color(0xFF000000)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Score Board
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildScoreCard('X', _scoreX, Colors.deepPurpleAccent),
                    Text(
                      'VS',
                      style: GoogleFonts.cairo(
                        color: Colors.white54,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    _buildScoreCard('O', _scoreO, Colors.purpleAccent),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Status indicator
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Container(
                  key: ValueKey(statusText),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    statusText,
                    style: GoogleFonts.cairo(
                      color: _winner != null
                          ? Colors.deepPurpleAccent
                          : _isDraw
                          ? Colors.orangeAccent
                          : Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              // Grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                    itemCount: 9,
                    itemBuilder: (_, index) => _buildCell(index),
                  ),
                ),
              ),
              const Spacer(),
              // Buttons
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _resetBoard,
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(
                          'جولة جديدة',
                          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.purpleAccent,
                          side: const BorderSide(color: Colors.purpleAccent),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _resetBoard();
                          setState(() {
                            _scoreX = 0;
                            _scoreO = 0;
                          });
                        },
                        icon: const Icon(Icons.sports_score_rounded),
                        label: Text(
                          'إعادة كاملة',
                          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4B0082),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: const StadiumBorder(),
                          elevation: 8,
                          shadowColor: Colors.deepPurple.withAlpha(120),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int index) {
    final value = _board[index];
    final isWinner = _winningLine.contains(index);

    return GestureDetector(
      onTap: () => _onCellTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: isWinner
              ? Colors.deepPurple.shade800.withAlpha(200)
              : Colors.white.withAlpha(15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isWinner ? Colors.deepPurpleAccent : Colors.white24,
            width: isWinner ? 2.5 : 1,
          ),
          boxShadow: isWinner
              ? [
                  BoxShadow(
                    color: Colors.deepPurpleAccent.withAlpha(120),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: value.isEmpty
                ? const SizedBox.shrink()
                : Text(
                    value,
                    key: ValueKey('$index-$value'),
                    style: GoogleFonts.cairo(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      color: value == 'X'
                          ? Colors.deepPurpleAccent
                          : Colors.purpleAccent,
                      shadows: [
                        Shadow(
                          color:
                              (value == 'X'
                                      ? Colors.deepPurpleAccent
                                      : Colors.purpleAccent)
                                  .withAlpha(150),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(String player, int score, Color color) {
    final isActive = _currentPlayer == player && _winner == null && !_isDraw;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: isActive ? color.withAlpha(50) : Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? color : Colors.white24,
          width: isActive ? 2 : 1,
        ),
        boxShadow: isActive
            ? [BoxShadow(color: color.withAlpha(80), blurRadius: 16)]
            : [],
      ),
      child: Column(
        children: [
          Text(
            player,
            style: GoogleFonts.cairo(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            '$score',
            style: GoogleFonts.cairo(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
