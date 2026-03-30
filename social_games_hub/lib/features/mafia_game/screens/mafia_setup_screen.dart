import 'package:flutter/material.dart';
import '../models/mafia_player.dart';
import 'mafia_reveal_screen.dart';
import '../../../shared/widgets/vibrant_background_wrapper.dart';
import '../../../shared/widgets/liquid_button.dart';
import '../../../shared/widgets/frosted_text_field.dart';

class MafiaSetupScreen extends StatefulWidget {
  const MafiaSetupScreen({super.key});

  @override
  State<MafiaSetupScreen> createState() => _MafiaSetupScreenState();
}

class _MafiaSetupScreenState extends State<MafiaSetupScreen> {
  // Pure local state, no Provider needed.
  final List<String> _playerNames = [];
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  int _selectedMafiaCount = 1;

  void _addPlayer() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    if (_playerNames.contains(name)) {
      _controller.clear();
      _focusNode.requestFocus();
      return;
    }
    setState(() => _playerNames.add(name));
    _controller.clear();
    _focusNode.requestFocus();
  }

  void _removePlayer(int index) {
    setState(() {
      _playerNames.removeAt(index);
      // Ensure selected mafia count stays valid when players are removed
      final maxMafiaAllowed = _getMaxMafiaCount();
      if (_selectedMafiaCount > maxMafiaAllowed) {
        _selectedMafiaCount = maxMafiaAllowed > 0 ? maxMafiaAllowed : 1;
      }
    });
  }

  int _getMaxMafiaCount() {
    // Mafia must be strictly less than half the total players
    final maxAllowed = (_playerNames.length - 1) ~/ 2;
    return maxAllowed > 0
        ? maxAllowed
        : 1; // Default to 1 if not enough players yet
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<MafiaPlayer> _assignRoles() {
    final count = _playerNames.length;
    final mafiaCount = _selectedMafiaCount;

    int doctorCount = 1;
    int detectiveCount = 1;

    List<MafiaRole> roles = [];
    for (int i = 0; i < mafiaCount; i++) {
      roles.add(MafiaRole.mafia);
    }
    for (int i = 0; i < doctorCount; i++) {
      roles.add(MafiaRole.doctor);
    }
    for (int i = 0; i < detectiveCount; i++) {
      roles.add(MafiaRole.detective);
    }

    // Fill the rest with citizens
    while (roles.length < count) {
      roles.add(MafiaRole.citizen);
    }

    // Shuffle roles randomly
    roles.shuffle();

    // Map names to roles
    return List.generate(
      count,
      (i) => MafiaPlayer(name: _playerNames[i], role: roles[i]),
    );
  }

  void _startGame() {
    final players = _assignRoles();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MafiaRevealScreen(players: players)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Minimum 4 players for a decent game (Mafia, Doctor, Detective, Citizen)
    final canStart = _playerNames.length >= 4;

    final localTheme = Theme.of(context).copyWith(
      scaffoldBackgroundColor: const Color(0xFF1A1A1A),
      primaryColor: const Color(0xFF4A0000),
      textTheme: Theme.of(
        context,
      ).textTheme.apply(bodyColor: Colors.white70, displayColor: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    );

    return Theme(
      data: localTheme,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text(
            'قرية المافيا',
            style: TextStyle(color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: VibrantBackgroundWrapper(
          gameType: GameType.mafia,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'أضف اللاعبين   (${_playerNames.length} / الحد الأدنى 4)',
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
                          onChanged: (_) {}, // Let + button handle addition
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
                  if (_playerNames.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'عدد المافيا:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withAlpha(60)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedMafiaCount,
                              dropdownColor: const Color(0xFF2D2A33),
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                              items: List.generate(
                                _getMaxMafiaCount(),
                                (i) => DropdownMenuItem(
                                  value: i + 1,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(fontSize: 18, color: Colors.white),
                                  ),
                                ),
                              ),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedMafiaCount = val);
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  Expanded(
                    child: _playerNames.isEmpty
                        ? const Center(
                            child: Text(
                              'لم يتم إضافة لاعبين بعد',
                              style: TextStyle(color: Colors.white70, fontSize: 16),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _playerNames.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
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
                                    _playerNames[index],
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
                      text: 'ابدأ توزيع الأدوار',
                      gradientColors: const [Color(0xFF8B0000), Color(0xFFE53935)],
                      onPressed: _startGame,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
