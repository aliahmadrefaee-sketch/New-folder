import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../data/whout_category.dart';

/// Represents a player's state for the current session.
class PlayerState {
  final String name;
  int outCount; // How many times they've been OUT this session
  int score; // Cumulative session score
  bool isCaught; // Was caught during reveal discussion
  bool guessedWord; // Successfully guessed the word while OUT

  PlayerState({required this.name})
    : outCount = 0,
      score = 0,
      isCaught = false,
      guessedWord = false;
}

/// Represents the role assigned to one player in a single round of reveals.
class PlayerRoundRole {
  final String playerName;
  final bool isOut;
  final String secretWord; // Only meaningful if isOut == false
  final String categoryName;

  PlayerRoundRole({
    required this.playerName,
    required this.isOut,
    required this.secretWord,
    required this.categoryName,
  });
}

/// The core state management class using Provider pattern.
/// Handles: player list, OUT-count tracking, Twice-Max exclusion,
/// round assignment, discussion timer, and session scoring.
class WhoutProvider extends ChangeNotifier {
  // ── Player Management ──────────────────────────────────────────────────
  final List<PlayerState> _players = [];
  List<PlayerState> get players => List.unmodifiable(_players);

  void addPlayer(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (_players.any((p) => p.name == trimmed)) return; // no duplicates
    _players.add(PlayerState(name: trimmed));
    notifyListeners();
  }

  void removePlayer(String name) {
    _players.removeWhere((p) => p.name == name);
    notifyListeners();
  }

  // ── Category & Round Setup ─────────────────────────────────────────────
  WhoutCategory? _selectedCategory;
  WhoutCategory? get selectedCategory => _selectedCategory;

  // Ordered list of player roles for the current round.
  List<PlayerRoundRole> _roundRoles = [];
  List<PlayerRoundRole> get roundRoles => List.unmodifiable(_roundRoles);

  int _revealIndex = 0;
  int get revealIndex => _revealIndex;
  bool get isRevealComplete => _revealIndex >= _roundRoles.length;
  PlayerRoundRole? get currentRole =>
      isRevealComplete ? null : _roundRoles[_revealIndex];

  /// Assigns roles for a new round. Uses "Twice Max" rule: players who
  /// have already been OUT 2 times are excluded from being chosen as OUT.
  void startRound(WhoutCategory category) {
    _selectedCategory = category;
    _revealIndex = 0;
    _roundRoles = [];

    // Determine who can still be OUT (has outCount < 2)
    final eligibleForOut = _players.where((p) => p.outCount < 2).toList();

    String? outPlayerName;
    if (eligibleForOut.isNotEmpty) {
      // Randomly pick one eligible player to be OUT
      final outPlayer = eligibleForOut[Random().nextInt(eligibleForOut.length)];
      outPlayer.outCount++;
      outPlayerName = outPlayer.name;
    }

    // Pick a random secret word from the category
    final words = List<String>.from(category.words)..shuffle();
    final secretWord = words.first;

    // Debug: log the selected word to terminal for leader reference
    debugPrint(
      '[WhoutProvider] 🎯 Category="${category.name}" SecretWord="$secretWord" OUT="$outPlayerName"',
    );

    // Build role list for all players (shuffle order for fairness)
    final shuffledPlayers = List<PlayerState>.from(_players)..shuffle();
    _roundRoles = shuffledPlayers.map((p) {
      return PlayerRoundRole(
        playerName: p.name,
        isOut: p.name == outPlayerName,
        secretWord: secretWord,
        categoryName: category.name,
      );
    }).toList();

    debugPrint(
      '[WhoutProvider] Reveal order: ${_roundRoles.map((r) => "${r.playerName}(${r.isOut ? "OUT" : "IN"})").join(", ")}',
    );

    notifyListeners();
  }

  /// Advance to the next player's reveal card.
  void advanceReveal() {
    if (!isRevealComplete) {
      _revealIndex++;
      notifyListeners();
    }
  }

  // ── Discussion Timer ───────────────────────────────────────────────────
  static const int _discussionSeconds = 180; // 3 minutes
  int _timerSeconds = _discussionSeconds;
  int get timerSeconds => _timerSeconds;
  bool _timerRunning = false;
  bool get timerRunning => _timerRunning;
  Timer? _discussionTimer;

  void startDiscussionTimer() {
    _timerSeconds = _discussionSeconds;
    _timerRunning = true;
    _discussionTimer?.cancel();
    _discussionTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timerSeconds > 0) {
        _timerSeconds--;
        notifyListeners();
      } else {
        t.cancel();
        _timerRunning = false;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void stopDiscussionTimer() {
    _discussionTimer?.cancel();
    _timerRunning = false;
    notifyListeners();
  }

  // ── Scoring ────────────────────────────────────────────────────────────
  /// Show which role was "OUT" this round.
  PlayerRoundRole? get outRole => _roundRoles.isEmpty
      ? null
      : _roundRoles.firstWhere((r) => r.isOut, orElse: () => _roundRoles.first);

  /// Mark whether the OUT player was caught by others (+5 pts to IN players).
  void markOutPlayerCaught(bool caught) {
    final out = outRole;
    if (out == null) return;
    if (!caught) {
      // OUT player wins: they get +10 points
      final p = _players.firstWhere(
        (p) => p.name == out.playerName,
        orElse: () => PlayerState(name: ''),
      );
      if (p.name.isNotEmpty) p.score += 10;
    } else {
      // IN players get +5 each
      for (final p in _players) {
        if (p.name != out.playerName) p.score += 5;
      }
    }
    notifyListeners();
  }

  /// Mark whether the OUT player successfully guessed the secret word (+5 pts).
  void markOutPlayerGuessed(bool guessed) {
    final out = outRole;
    if (out == null) return;
    if (guessed) {
      final p = _players.firstWhere(
        (p) => p.name == out.playerName,
        orElse: () => PlayerState(name: ''),
      );
      if (p.name.isNotEmpty) p.score += 5;
    }
    notifyListeners();
  }

  // ── Session Reset ──────────────────────────────────────────────────────
  void resetSession() {
    for (final p in _players) {
      p.outCount = 0;
      p.score = 0;
      p.isCaught = false;
      p.guessedWord = false;
    }
    _selectedCategory = null;
    _roundRoles = [];
    _revealIndex = 0;
    stopDiscussionTimer();
    notifyListeners();
  }

  @override
  void dispose() {
    _discussionTimer?.cancel();
    super.dispose();
  }
}
