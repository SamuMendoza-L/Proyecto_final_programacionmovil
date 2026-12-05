enum FlowCashRole { freelancer }

extension FlowCashRoleLabel on FlowCashRole {
  String get label => switch (this) {
    FlowCashRole.freelancer => 'Freelancer',
  };

  String get firestoreValue => switch (this) {
    FlowCashRole.freelancer => 'freelancer',
  };

  static FlowCashRole fromFirestore(String? value) => switch (value) {
    'freelancer' => FlowCashRole.freelancer,
    _ => throw FormatException('Rol de FlowCash no válido: $value'),
  };
}

class FlowCashUser {
  const FlowCashUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String uid;
  final String email;
  final String displayName;
  final FlowCashRole role;
}
