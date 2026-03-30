import 'package:flutter/material.dart';
import '../../../shared/widgets/vibrant_background_wrapper.dart';
import '../models/mafia_player.dart';
import 'mafia_morning_screen.dart';

class MafiaNightScreen extends StatefulWidget {
  final List<MafiaPlayer> players;

  const MafiaNightScreen({super.key, required this.players});

  @override
  State<MafiaNightScreen> createState() => _MafiaNightScreenState();
}

class _MafiaNightScreenState extends State<MafiaNightScreen> {
  bool _hideRoles = true;
  MafiaPlayer? _mafiaTarget;
  MafiaPlayer? _doctorTarget;
  MafiaPlayer? _detectiveCheck;

  bool get _nightReady {
    final mafiaAlive = widget.players.any(
      (p) => p.role == MafiaRole.mafia && !p.isDead,
    );
    final doctorAlive = widget.players.any(
      (p) => p.role == MafiaRole.doctor && !p.isDead,
    );
    final detectiveAlive = widget.players.any(
      (p) => p.role == MafiaRole.detective && !p.isDead,
    );

    if (mafiaAlive && _mafiaTarget == null) return false;
    if (doctorAlive && _doctorTarget == null) return false;
    if (detectiveAlive && _detectiveCheck == null) return false;

    return true;
  }

  void _finishNight() {
    String resultMessage;

    if (_mafiaTarget != null && _mafiaTarget == _doctorTarget) {
      // 4. Morning result exactly as requested when saved
      resultMessage = 'الطبيب أنقذ الضحية';
    } else if (_mafiaTarget != null) {
      _mafiaTarget!.isDead = true;
      // 4. Morning result exactly as requested when killed
      resultMessage = 'المافيا قتلت ${_mafiaTarget!.name}';
    } else {
      resultMessage = 'ليلة هادئة، لم يمت أحد';
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MafiaMorningScreen(
          players: widget.players,
          nightResultMessage: resultMessage,
        ),
      ),
    );
  }

  // 1 & 3. Logic Fix: Add excludeMafia flag to prevent self-killing
  void _selectTarget({
    required String title,
    required MafiaPlayer? currentTarget,
    required ValueChanged<MafiaPlayer?> onSelected,
    bool excludeMafia = false,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        // Filter out dead players, and optionally exclude Mafia members
        final selectablePlayers = widget.players.where((p) {
          if (p.isDead) return false;
          if (excludeMafia && p.role == MafiaRole.mafia) return false;
          return true;
        }).toList();

        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (selectablePlayers.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'لا يوجد شخص متاح للاختيار',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: selectablePlayers
                        .map(
                          (p) => ListTile(
                            title: Text(
                              p.name,
                              textDirection: TextDirection.rtl,
                            ),
                            trailing: p == currentTarget
                                ? const Icon(Icons.check, color: Colors.green)
                                : null,
                            onTap: () {
                              onSelected(p);
                              Navigator.pop(context);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localTheme = Theme.of(context).copyWith(
      scaffoldBackgroundColor: const Color(0xFF1A1A1A),
      primaryColor: const Color(0xFF4A0000),
      textTheme: Theme.of(
        context,
      ).textTheme.apply(bodyColor: Colors.white70, displayColor: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
      ),
    );

    return Theme(
      data: localTheme,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('إدارة الليل (للقائد)'),
          centerTitle: true,
          automaticallyImplyLeading: false,
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(_hideRoles ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _hideRoles = !_hideRoles),
            ),
          ],
        ),
        body: VibrantBackgroundWrapper(
          gameType: GameType.mafia,
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 16,
                  ),
                  color: Colors.red.shade900.withAlpha(50),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.local_fire_department,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'عدد المافيا في هذه الجولة: ${widget.players.where((p) => p.role == MafiaRole.mafia).length}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.players.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final player = widget.players[index];
                      return Card(
                        color: player.isDead
                            ? Colors.red.shade900.withAlpha(100)
                            : null,
                        child: ListTile(
                          title: Text(
                            player.name,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              decoration: player.isDead
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: player.isDead ? Colors.grey : null,
                            ),
                          ),
                          subtitle: _hideRoles
                              ? const Text(
                                  '***',
                                  textDirection: TextDirection.rtl,
                                )
                              : Text(
                                  player.role.arabicName,
                                  textDirection: TextDirection.rtl,
                                ),
                          leading: player.isDead
                              ? const Icon(
                                  Icons.sentiment_very_dissatisfied,
                                  color: Colors.red,
                                )
                              : const Icon(Icons.person),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).cardColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'أحداث الليل',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (widget.players.any(
                        (p) => p.role == MafiaRole.mafia && !p.isDead,
                      ))
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade900,
                          ),
                          icon: const Icon(
                            Icons.local_fire_department,
                            color: Colors.white,
                          ),
                          label: Text(
                            _mafiaTarget == null
                                ? 'من تقتل المافيا؟'
                                : 'ضحية المافيا: ${_mafiaTarget!.name}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          onPressed: () => _selectTarget(
                            title: 'اختر ضحية المافيا',
                            currentTarget: _mafiaTarget,
                            onSelected: (p) => setState(() => _mafiaTarget = p),
                            excludeMafia:
                                true, // 1. Mafia cannot select a Mafia
                          ),
                        ),
                      const SizedBox(height: 8),
                      if (widget.players.any(
                        (p) => p.role == MafiaRole.doctor && !p.isDead,
                      ))
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade900,
                          ),
                          icon: const Icon(Icons.favorite, color: Colors.white),
                          label: Text(
                            _doctorTarget == null
                                ? 'من ينقذ الطبيب؟'
                                : 'ينقذ الطبيب: ${_doctorTarget!.name}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          onPressed: () => _selectTarget(
                            title: 'اختر من ينقذه الطبيب',
                            currentTarget: _doctorTarget,
                            onSelected: (p) =>
                                setState(() => _doctorTarget = p),
                          ),
                        ),
                      const SizedBox(height: 8),
                      if (widget.players.any(
                        (p) => p.role == MafiaRole.detective && !p.isDead,
                      ))
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade900,
                          ),
                          icon: const Icon(Icons.search, color: Colors.white),
                          label: Text(
                            _detectiveCheck == null
                                ? 'من يكشف المحقق؟'
                                : 'كشف المحقق: ${_detectiveCheck!.name}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          // Fix: passed parameters clearly named
                          onPressed: () => _selectTarget(
                            title: 'اختر من يكشفه المحقق',
                            currentTarget: _detectiveCheck,
                            onSelected: (p) {
                              setState(() => _detectiveCheck = p);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${p!.name} هو: ${p.role == MafiaRole.mafia ? "مافيا! 🔴" : "ليس مافيا 🟢"}',
                                    textDirection: TextDirection.rtl,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _nightReady ? _finishNight : null,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'إشراق الصباح ☀️',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
