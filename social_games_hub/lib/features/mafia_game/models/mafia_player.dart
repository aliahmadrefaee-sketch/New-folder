/// Defines the possible roles in the Mafia game.
enum MafiaRole { mafia, doctor, detective, citizen }

/// Helper extension to get Arabic names and descriptions for roles.
extension MafiaRoleDetails on MafiaRole {
  String get arabicName {
    switch (this) {
      case MafiaRole.mafia:
        return 'مافيا';
      case MafiaRole.doctor:
        return 'طبيب';
      case MafiaRole.detective:
        return 'محقق';
      case MafiaRole.citizen:
        return 'مواطن';
    }
  }

  String get description {
    switch (this) {
      case MafiaRole.mafia:
        return 'أنت القاتل! في الليل، اتفق مع باقي المافيا (إن وجدوا) لاختيار ضحية.';
      case MafiaRole.doctor:
        return 'أنت الطبيب! كل ليلة يمكنك اختيار شخص واحد لإنقاذه من المافيا (يمكنك إنقاذ نفسك).';
      case MafiaRole.detective:
        return 'أنت المحقق! كل ليلة اختر شخصاً لتكتشف إن كان مافيا أم لا.';
      case MafiaRole.citizen:
        return 'أنت مواطن صالح. ساعد القرية في النقاش الصباحي لاكتشاف المافيا والتخلص منهم.';
    }
  }
}

/// A simple plain-Dart data class that travels between screens by reference.
/// Represents a player in the Mafia game.
class MafiaPlayer {
  final String name;
  final MafiaRole role;
  bool isDead;

  MafiaPlayer({required this.name, required this.role, this.isDead = false});

  @override
  String toString() => '$name (${role.arabicName}) - Dead: $isDead';
}
