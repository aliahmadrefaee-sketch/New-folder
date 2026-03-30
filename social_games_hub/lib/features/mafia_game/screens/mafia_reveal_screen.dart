import 'package:flutter/material.dart';
import '../models/mafia_player.dart';
import 'mafia_night_screen.dart';

enum _MafiaRevealStep { passPhone, showRole, blindFinish }

class MafiaRevealScreen extends StatefulWidget {
  final List<MafiaPlayer> players;

  const MafiaRevealScreen({super.key, required this.players});

  @override
  State<MafiaRevealScreen> createState() => _MafiaRevealScreenState();
}

class _MafiaRevealScreenState extends State<MafiaRevealScreen> {
  int _index = 0;
  _MafiaRevealStep _step = _MafiaRevealStep.passPhone;

  bool get _isLast => _index == widget.players.length - 1;
  MafiaPlayer get _current => widget.players[_index];

  void _onReady() => setState(() => _step = _MafiaRevealStep.showRole);

  void _onUnderstood() {
    if (_isLast) {
      // Security: hide the last role before giving back to leader
      setState(() => _step = _MafiaRevealStep.blindFinish);
    } else {
      setState(() {
        _index++;
        _step = _MafiaRevealStep.passPhone;
      });
    }
  }

  void _revealToLeader() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MafiaNightScreen(players: widget.players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: switch (_step) {
          _MafiaRevealStep.passPhone => _buildPassPhone(),
          _MafiaRevealStep.showRole => _buildRoleCard(),
          _MafiaRevealStep.blindFinish => _buildBlindFinish(),
        },
      ),
    );
  }

  Widget _buildPassPhone() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.phone_android, size: 80, color: Colors.grey),
            const SizedBox(height: 32),
            const Text(
              'مرر الهاتف إلى',
              style: TextStyle(fontSize: 22, color: Colors.grey),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 8),
            Text(
              _current.name,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _onReady,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('أنا جاهز', style: TextStyle(fontSize: 20)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(MafiaRole role) {
    switch (role) {
      case MafiaRole.mafia:
        return Colors.red.shade900;
      case MafiaRole.doctor:
        return Colors.green.shade800;
      case MafiaRole.detective:
        return Colors.blue.shade800;
      case MafiaRole.citizen:
        return Colors.grey.shade800;
    }
  }

  IconData _getRoleIcon(MafiaRole role) {
    switch (role) {
      case MafiaRole.mafia:
        return Icons.local_fire_department;
      case MafiaRole.doctor:
        return Icons.favorite;
      case MafiaRole.detective:
        return Icons.search;
      case MafiaRole.citizen:
        return Icons.person;
    }
  }

  Widget _buildRoleCard() {
    final role = _current.role;
    final bg = _getRoleColor(role);

    return Container(
      color: bg,
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_getRoleIcon(role), size: 90, color: Colors.white),
          const SizedBox(height: 24),
          Text(
            role.arabicName,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            role.description,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 20,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: bg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _onUnderstood,
              child: const Text(
                'تم الفهم (إخفاء)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlindFinish() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.settings_suggest, size: 90, color: Colors.indigo),
            const SizedBox(height: 32),
            const Text(
              'استيقظت القرية!',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'مرر الهاتف إلى القائد لتبدأ اللعبة',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 60),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo.shade800,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _revealToLeader,
                child: const Text(
                  '🔑  لوحة القائد (سري)',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
