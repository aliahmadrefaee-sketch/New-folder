import 'package:flutter/material.dart';

enum GameType { mafia, whosOut, infoChallenge }

class VibrantBackgroundWrapper extends StatelessWidget {
  final Widget child;
  final GameType gameType;

  const VibrantBackgroundWrapper({
    super.key,
    required this.child,
    required this.gameType,
  });

  @override
  Widget build(BuildContext context) {
    if (gameType == GameType.mafia) {
      return Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF330000), Color(0xFF000000)],
            center: Alignment.center,
            radius: 1.0,
          ),
        ),
        child: child,
      );
    }

    List<Color> gradientColors;

    switch (gameType) {
      case GameType.whosOut:
        // Tropical Orange to Bright Yellow
        gradientColors = const [Color(0xFFF12711), Color(0xFFF5AF19)];
        break;
      case GameType.infoChallenge:
        // Ocean Blue to Cyan
        gradientColors = const [Color(0xFF00C6FF), Color(0xFF0072FF)];
        break;
      default:
        gradientColors = const [Colors.black, Colors.black];
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: child,
    );
  }
}
