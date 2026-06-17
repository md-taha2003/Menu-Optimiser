import 'ingredient.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.dishId,
    required this.ingredientId,
    required this.quantityUsed,
    required this.unit,
    this.userId,
    this.ingredient,
  });

  final String id;
  final String? userId;
  final String dishId;
  final String ingredientId;
  final double quantityUsed;
  final String unit;
  final Ingredient? ingredient;

  factory Recipe.fromMap(Map<String, dynamic> map) {
    final nestedIngredient = map['ingredients'];
    return Recipe(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      dishId: map['dish_id'] as String,
      ingredientId: map['ingredient_id'] as String,
      quantityUsed: _toDouble(map['quantity_used']),
      unit: (map['unit'] as String?)?.trim() ?? '',
      ingredient: nestedIngredient is Map
          ? Ingredient.fromMap(Map<String, dynamic>.from(nestedIngredient))
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dish_id': dishId,
      'ingredient_id': ingredientId,
      'quantity_used': quantityUsed,
      'unit': unit.trim(),
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
