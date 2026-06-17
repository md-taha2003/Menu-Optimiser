class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.packSize,
    required this.packCost,
    required this.unit,
    this.userId,
    this.createdAt,
  });

  final String id;
  final String? userId;
  final String name;
  final double packSize;
  final double packCost;
  final String unit;
  final DateTime? createdAt;

  Ingredient copyWith({
    String? id,
    String? userId,
    String? name,
    double? packSize,
    double? packCost,
    String? unit,
    DateTime? createdAt,
  }) {
    return Ingredient(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      packSize: packSize ?? this.packSize,
      packCost: packCost ?? this.packCost,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      name: (map['name'] as String?)?.trim() ?? '',
      packSize: _toDouble(map['pack_size']),
      packCost: _toDouble(map['pack_cost']),
      unit: (map['unit'] as String?)?.trim() ?? '',
      createdAt: map['created_at'] == null
          ? null
          : DateTime.tryParse(map['created_at'].toString()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'pack_size': packSize,
      'pack_cost': packCost,
      'unit': unit.trim(),
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
