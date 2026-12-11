class AluminumProfile {
  final String id;
  final String code;
  final String name;
  final double lengthMm;
  final double weightKgPerM;
  final double pricePerMeter;
  final String color;

  const AluminumProfile({
    required this.id,
    required this.code,
    required this.name,
    required this.lengthMm,
    required this.weightKgPerM,
    required this.pricePerMeter,
    this.color = 'Silver',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'lengthMm': lengthMm,
      'weightKgPerM': weightKgPerM,
      'pricePerMeter': pricePerMeter,
      'color': color,
    };
  }

  factory AluminumProfile.fromMap(Map<String, dynamic> map) {
    return AluminumProfile(
      id: map['id'] ?? '',
      code: map['code'] ?? '',
      name: map['name'] ?? '',
      lengthMm: (map['lengthMm'] ?? 0).toDouble(),
      weightKgPerM: (map['weightKgPerM'] ?? 0).toDouble(),
      pricePerMeter: (map['pricePerMeter'] ?? 0).toDouble(),
      color: map['color'] ?? 'Silver',
    );
  }
}
