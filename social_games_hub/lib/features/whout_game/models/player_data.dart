/// A simple plain-Dart data class that travels between screens by reference.
/// Mutations to [outCount] and [score] are visible to all screens holding
/// the same list — no Provider or setState required.
class PlayerData {
  final String name;
  int outCount; // Tracks the "Twice Max" limit
  int score;

  PlayerData(this.name) : outCount = 0, score = 0;
}

/// Holds the role assignment for one player in a single round.
class RoundRole {
  final PlayerData player;
  final bool isOut;
  final String secretWord;
  final String categoryName;

  RoundRole({
    required this.player,
    required this.isOut,
    required this.secretWord,
    required this.categoryName,
  });
}
