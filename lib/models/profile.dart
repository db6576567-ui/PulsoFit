class Profile {
  const Profile({
    this.name = 'Atleta',
    this.email = '',
    this.heightCm = 170,
    this.weightKg = 70,
    this.goalSteps = 6000,
  });

  final String name;
  final String email;
  final int heightCm;
  final int weightKg;
  final int goalSteps;

  /// Longitud de paso estimada a partir de la estatura.
  double get strideMeters => heightCm * 0.415 / 100;

  String get firstName => name.trim().split(' ').first;
  String get initial => name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'goalSteps': goalSteps,
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        name: j['name'] as String,
        email: j['email'] as String? ?? '',
        heightCm: j['heightCm'] as int,
        weightKg: j['weightKg'] as int,
        goalSteps: j['goalSteps'] as int? ?? 6000,
      );
}
