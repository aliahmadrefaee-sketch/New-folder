import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Liquid Glass Palette ───────────────────────────────────────────────────
const _kNeonTeal = Color(0xFF00F5FF);      // Brighter neon cyan
const _kNeonPurple = Color(0xFFC084FC);
const _kNeonCoral = Color(0xFFFF7A85);
const _kDeepBackground = Color(0xFF0A0F1E); // Deep navy Liquid Glass base

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SUDOKU LOGIC ENGINE
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
enum SudokuDifficulty { easy, medium, hard }

class SudokuGenerator {
  final Random _random = Random();
  late List<List<int>> _grid;
  late List<List<int>> _solution;

  SudokuGenerator() {
    _grid = List.generate(9, (_) => List.filled(9, 0));
    _solution = List.generate(9, (_) => List.filled(9, 0));
  }

  void generate(SudokuDifficulty diff) {
    _grid = List.generate(9, (_) => List.filled(9, 0));
    _fillDiagonal();
    _fillRemaining(0, 3);
    
    // Save the complete solution
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 9; j++) {
        _solution[i][j] = _grid[i][j];
      }
    }
    
    int toRemove;
    switch(diff) {
      case SudokuDifficulty.easy: toRemove = 30; break;
      case SudokuDifficulty.medium: toRemove = 45; break;
      case SudokuDifficulty.hard: toRemove = 58; break;
    }
    _removeDigits(toRemove);
  }

  bool _fillDiagonal() {
    for (int i = 0; i < 9; i = i + 3) {
      _fillBox(i, i);
    }
    return true;
  }

  bool _unUsedInBox(int rowStart, int colStart, int num) {
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (_grid[rowStart + i][colStart + j] == num) {
          return false;
        }
      }
    }
    return true;
  }

  void _fillBox(int rowStart, int colStart) {
    int num;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        do {
          num = _random.nextInt(9) + 1;
        } while (!_unUsedInBox(rowStart, colStart, num));
        _grid[rowStart + i][colStart + j] = num;
      }
    }
  }

  bool _checkIfSafe(int i, int j, int num) {
    return (_unUsedInRow(i, num) &&
        _unUsedInCol(j, num) &&
        _unUsedInBox(i - i % 3, j - j % 3, num));
  }

  bool _unUsedInRow(int i, int num) {
    for (int j = 0; j < 9; j++) {
      if (_grid[i][j] == num) return false;
    }
    return true;
  }

  bool _unUsedInCol(int j, int num) {
    for (int i = 0; i < 9; i++) {
      if (_grid[i][j] == num) return false;
    }
    return true;
  }

  bool _fillRemaining(int i, int j) {
    if (j >= 9 && i < 9 - 1) {
      i = i + 1;
      j = 0;
    }
    if (i >= 9 && j >= 9) return true;
    if (i < 3) {
      if (j < 3) {
        j = 3;
      }
    } else if (i < 9 - 3) {
      if (j == (i ~/ 3) * 3) {
        j = j + 3;
      }
    } else {
      if (j == 9 - 3) {
        i = i + 1;
        j = 0;
        if (i >= 9) return true;
      }
    }

    for (int num = 1; num <= 9; num++) {
      if (_checkIfSafe(i, j, num)) {
        _grid[i][j] = num;
        if (_fillRemaining(i, j + 1)) return true;
        _grid[i][j] = 0;
      }
    }
    return false;
  }

  void _removeDigits(int count) {
    int c = count;
    while (c != 0) {
      int cellId = _random.nextInt(81);
      int i = (cellId / 9).floor();
      int j = cellId % 9;
      if (j != 0) j = j - 1;

      if (_grid[i][j] != 0) {
        c--;
        _grid[i][j] = 0;
      }
    }
  }

  List<List<int>> get puzzle => _grid;
  List<List<int>> get solved => _solution;
}


// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// UI SCREEN
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class LiquidSudokuScreen extends StatefulWidget {
  const LiquidSudokuScreen({super.key});

  @override
  State<LiquidSudokuScreen> createState() => _LiquidSudokuScreenState();
}

class _LiquidSudokuScreenState extends State<LiquidSudokuScreen> {
  late List<List<int>> _grid;
  late List<List<int>> _solution;
  late List<List<bool>> _initialCells;

  int? _selectedRow;
  int? _selectedCol;
  
  bool _isComplete = false;
  SudokuDifficulty _difficulty = SudokuDifficulty.easy;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    final generator = SudokuGenerator()..generate(_difficulty);
    _grid = List.generate(9, (i) => List.from(generator.puzzle[i]));
    _solution = generator.solved;
    
    _initialCells = List.generate(
      9,
      (r) => List.generate(9, (c) => _grid[r][c] != 0),
    );

    _selectedRow = null;
    _selectedCol = null;
    _isComplete = false;
    setState(() {});
  }

  void _onCellTapped(int row, int col) {
    setState(() {
      _selectedRow = row;
      _selectedCol = col;
    });
  }

  void _onNumberInput(int number) {
    if (_selectedRow == null || _selectedCol == null || _isComplete) return;

    if (!_initialCells[_selectedRow!][_selectedCol!]) {
      setState(() {
        _grid[_selectedRow!][_selectedCol!] = number;
        _checkCompletion();
      });
    }
  }
  
  void _onErase() {
      if (_selectedRow == null || _selectedCol == null || _isComplete) return;

    if (!_initialCells[_selectedRow!][_selectedCol!]) {
      setState(() {
        _grid[_selectedRow!][_selectedCol!] = 0;
      });
    }
  }

  void _checkCompletion() {
    bool complete = true;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_grid[r][c] == 0) complete = false;
        if (_grid[r][c] != _solution[r][c]) {
          return; // Still errors
        }
      }
    }
    if (complete) {
      _isComplete = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Liquid Sudoku',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 28),
            onPressed: _startNewGame,
          )
        ],
      ),
      body: Stack(
        children: [
          // ── Ambient Liquid Background ──
          Container(color: _kDeepBackground),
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
            top: MediaQuery.of(context).size.height * 0.4,
            left: screenW * 0.2,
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

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                // ── Difficulty Buttons ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildDifficultyButton('Easy ⚡', SudokuDifficulty.easy, _kNeonTeal),
                      _buildDifficultyButton('Medium 🔥', SudokuDifficulty.medium, _kNeonPurple),
                      _buildDifficultyButton('Hard 💀', SudokuDifficulty.hard, _kNeonCoral),
                    ],
                  ),
                ),
                 const SizedBox(height: 16),
                // ── The Grid Glass Container ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(35),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(40),
                          blurRadius: 30,
                          spreadRadius: 10,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(35),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(20),
                            borderRadius: BorderRadius.circular(35),
                            border: Border.all(
                              color: Colors.white.withAlpha(100),
                              width: 0.5,
                            ),
                          ),
                          child: _buildSudokuGridRowByRow(screenW - 64),
                        ),
                      ),
                    ),
                  ),
                ),
                
                if (_isComplete)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'COMPLETED!',
                      style: GoogleFonts.orbitron(
                        color: _kNeonTeal,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(color: _kNeonTeal.withAlpha(200), blurRadius: 20)
                        ],
                      ),
                    ),
                  )
                else
                  const Spacer(),

                // ── Number Pad ──
                Padding(
                  padding: const EdgeInsets.only(bottom: 32, left: 16, right: 16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(5, (index) => _buildInputKey(index + 1)),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ...List.generate(4, (index) => _buildInputKey(index + 6)),
                          _buildEraseKey(),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSudokuGridRowByRow(double containerWidth) {
    // 9 columns + 2 thick borders + 6 thin borders inside
    // For simplicity, just divide space evenly and draw borders on the cells
    final double cellSize = (containerWidth / 9).floorToDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(9, (r) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(9, (c) {
            
            final val = _grid[r][c];
            final isInitial = _initialCells[r][c];
            final isSelected = _selectedRow == r && _selectedCol == c;
            
            // Highlight cells with the same number
            bool isSameNumber = false;
            if (_selectedRow != null && _selectedCol != null) {
               final selVal = _grid[_selectedRow!][_selectedCol!];
               if (selVal != 0 && selVal == val) {
                 isSameNumber = true;
               }
            }
            
            // Highlight row, column, and block of selected cell
            bool isRelated = false;
            if (_selectedRow != null && _selectedCol != null && !isSelected && !isSameNumber) {
               if (_selectedRow == r || _selectedCol == c) {
                 isRelated = true;
               } else {
                 final blockRow = (_selectedRow! ~/ 3) * 3;
                 final blockCol = (_selectedCol! ~/ 3) * 3;
                 if (r >= blockRow && r < blockRow + 3 && c >= blockCol && c < blockCol + 3) {
                   isRelated = true;
                 }
               }
            }

            final isError = val != 0 && val != _solution[r][c] && !isInitial;

            // Border styling to create the 3x3 blocks
            final border = Border(
              top: BorderSide(color: Colors.white.withAlpha(r % 3 == 0 ? 100 : 30), width: r % 3 == 0 ? 1.5 : 0.5),
              left: BorderSide(color: Colors.white.withAlpha(c % 3 == 0 ? 100 : 30), width: c % 3 == 0 ? 1.5 : 0.5),
              right: c == 8 ? BorderSide(color: Colors.white.withAlpha(100), width: 1.5) : BorderSide.none,
              bottom: r == 8 ? BorderSide(color: Colors.white.withAlpha(100), width: 1.5) : BorderSide.none,
            );

            Color bgColor = Colors.transparent;
            if (isSelected) {
               bgColor = _kNeonTeal.withAlpha(60);
            } else if (isSameNumber) {
               bgColor = _kNeonTeal.withAlpha(30);
            } else if (isRelated) {
               bgColor = Colors.white.withAlpha(10);
            }

            return GestureDetector(
              onTap: () => _onCellTapped(r, c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  color: bgColor,
                  border: border,
                  boxShadow: isSelected
                      ? [BoxShadow(color: _kNeonTeal.withAlpha(100), blurRadius: 15)]
                      : null,
                ),
                child: Center(
                  child: val == 0
                      ? const SizedBox()
                      : Text(
                          val.toString(),
                          style: GoogleFonts.cairo(
                            fontSize: 22,
                            fontWeight: isInitial ? FontWeight.w900 : FontWeight.w600,
                            color: isError
                                ? _kNeonCoral
                                : isInitial
                                    ? Colors.white
                                    : _kNeonTeal,
                            shadows: isError || !isInitial
                                ? [
                                    Shadow(
                                        color: (isError ? _kNeonCoral : _kNeonTeal).withAlpha(200),
                                        blurRadius: 10)
                                  ]
                                : null,
                          ),
                        ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }

  Widget _buildInputKey(int number) {
    return GestureDetector(
      onTap: () => _onNumberInput(number),
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(15),
          border: Border.all(color: Colors.white.withAlpha(100), width: 0.5),
          boxShadow: [
             BoxShadow(
               color: _kNeonPurple.withAlpha(30),
               blurRadius: 10,
               spreadRadius: 2,
             )
          ]
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(35),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: Center(
              child: Text(
                number.toString(),
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(color: _kNeonPurple.withAlpha(200), blurRadius: 15)
                  ]
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildEraseKey() {
    return GestureDetector(
      onTap: _onErase,
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(15),
          border: Border.all(color: Colors.white.withAlpha(100), width: 0.5),
          boxShadow: [
             BoxShadow(
               color: _kNeonCoral.withAlpha(30),
               blurRadius: 10,
               spreadRadius: 2,
             )
          ]
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(35),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: Center(
              child: Icon(
                Icons.backspace_rounded,
                color: _kNeonCoral,
                size: 26,
                shadows: [
                   Shadow(color: _kNeonCoral.withAlpha(200), blurRadius: 15)
                ],
              )
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(String label, SudokuDifficulty diff, Color color) {
    final isSelected = _difficulty == diff;
    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          setState(() {
            _difficulty = diff;
            _startNewGame();
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withAlpha(60) : Colors.white.withAlpha(15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.white.withAlpha(80),
            width: isSelected ? 1.5 : 0.5,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withAlpha(80), blurRadius: 10)]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// Alias so existing imports using `SudokuScreen` continue to work.
typedef SudokuScreen = LiquidSudokuScreen;
