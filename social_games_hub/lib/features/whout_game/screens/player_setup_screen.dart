import 'package:flutter/material.dart';
import '../models/player_data.dart';
import 'whout_category_screen.dart';
import '../../../shared/widgets/vibrant_background_wrapper.dart';
import '../../../shared/widgets/liquid_button.dart';
import '../../../shared/widgets/frosted_text_field.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({super.key});

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  // Player list lives here; no Provider needed
  final List<PlayerData> _players = [];
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  void _addPlayer() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    if (_players.any((p) => p.name == name)) {
      // Duplicate name
      _controller.clear();
      _focusNode.requestFocus();
      return;
    }
    setState(() => _players.add(PlayerData(name)));
    _controller.clear();
    _focusNode.requestFocus();
    debugPrint('[PlayerSetup] Added player: $name (total: ${_players.length})');
  }

  void _removePlayer(int index) {
    setState(() => _players.removeAt(index));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canStart = _players.length >= 3;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('برا السالفة'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: VibrantBackgroundWrapper(
        gameType: GameType.whosOut,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'أضف اللاعبين   (${_players.length} / الحد الأدنى 3)',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: FrostedTextField(
                        controller: _controller,
                        hintText: 'اسم اللاعب...',
                        onChanged: (_) {}, // handled by onSubmitted in original, but FrostedTextField doesn't expose it directly yet. We will just let users press the + button
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _addPlayer,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(50),
                          border: Border.all(color: Colors.white.withAlpha(100)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(20),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: _players.isEmpty
                      ? const Center(
                          child: Text(
                            'لم يتم إضافة لاعبين بعد',
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _players.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final player = _players[index];
                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(30),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withAlpha(60)),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.white.withAlpha(50),
                                  foregroundColor: Colors.white,
                                  child: Text('${index + 1}'),
                                ),
                                title: Text(
                                  player.name,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Color(0xFFFF6584),
                                  ),
                                  onPressed: () => _removePlayer(index),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 24),
                if (canStart)
                  LiquidButton(
                    text: 'ابدأ اللعبة',
                    gradientColors: const [Color(0xFFF12711), Color(0xFFF5AF19)],
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              WhoutCategoryScreen(players: _players),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
