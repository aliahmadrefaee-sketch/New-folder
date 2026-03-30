import 'dart:math';
import 'package:flutter/material.dart';
import '../data/whout_database.dart';
import '../models/player_data.dart';
import 'player_reveal_screen.dart';

class WhoutCategoryScreen extends StatelessWidget {
  /// The full player list, passed by reference from PlayerSetupScreen.
  final List<PlayerData> players;

  const WhoutCategoryScreen({super.key, required this.players});

  /// Builds roles for every player and returns them as an ordered shuffle list.
  List<RoundRole> _buildRoles(String categoryName, List<String> words) {
    // --- Twice-Max Rule ---
    // Only players with outCount < 2 are eligible to be OUT
    final eligible = players.where((p) => p.outCount < 2).toList();

    PlayerData? outPlayer;
    if (eligible.isNotEmpty) {
      outPlayer = eligible[Random().nextInt(eligible.length)];
      outPlayer.outCount++; // Mutate directly — visible everywhere
    }

    // Pick a random secret word from the category
    final shuffledWords = List<String>.from(words)..shuffle();
    final secretWord = shuffledWords.first;

    debugPrint(
      '[WhoutCategory] 🎯 Category="$categoryName"  '
      'Word="$secretWord"  OUT="${outPlayer?.name ?? "none"}"',
    );

    // The OUT player must receive the role last
    final inPlayers = players.where((p) => p != outPlayer).toList()..shuffle();
    final sortedPlayers = [...inPlayers];
    if (outPlayer != null) sortedPlayers.add(outPlayer);

    return sortedPlayers.map((p) {
      return RoundRole(
        player: p,
        isOut: p == outPlayer,
        secretWord: secretWord,
        categoryName: categoryName,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اختر التصنيف'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'اختر تصنيف الكلمات لهذه الجولة:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                itemCount: WhoutDatabase.categories.length,
                itemBuilder: (context, i) {
                  final cat = WhoutDatabase.categories[i];
                  return _CategoryCard(
                    name: cat.name,
                    icon: cat.icon,
                    gradientColors: [
                      Colors.purple.shade300,
                      Colors.deepPurple.shade900,
                    ],
                    onTap: () {
                      debugPrint('[WhoutCategory] "${cat.name}" tapped');

                      if (players.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'لا يوجد لاعبين! عد وأضف لاعبين أولاً.',
                              textDirection: TextDirection.rtl,
                            ),
                          ),
                        );
                        return;
                      }

                      // Build roles entirely here — no Provider at all
                      final roles = _buildRoles(cat.name, cat.words);

                      debugPrint(
                        '[WhoutCategory] Reveal order: '
                        '${roles.map((r) => "${r.player.name}(${r.isOut ? "OUT" : "IN"})").join(", ")}',
                      );

                      // Pass everything directly to the reveal screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlayerRevealScreen(
                            roles: roles,
                            allPlayers: players,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.name,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: Colors.white.withAlpha(80),
        highlightColor: Colors.white.withAlpha(40),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: gradientColors.last.withAlpha(100),
                blurRadius: 10,
                offset: const Offset(2, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 50, color: Colors.white),
              const SizedBox(height: 16),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
