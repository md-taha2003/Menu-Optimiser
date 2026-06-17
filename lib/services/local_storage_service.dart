import 'package:hive_flutter/hive_flutter.dart';

import '../models/dish.dart';
import '../models/recipe.dart';

class LocalStorageService {
  static const _cacheBoxName = 'menu_cache';
  static const _temporaryBoxName = 'temporary_data';
  static const _ocrKey = 'latest_ocr';

  late final Box<dynamic> _cache;
  late final Box<dynamic> _temporary;

  Future<void> initialize() async {
    await Hive.initFlutter();
    _cache = await Hive.openBox<dynamic>(_cacheBoxName);
    _temporary = await Hive.openBox<dynamic>(_temporaryBoxName);
  }

  Future<void> cacheDishes(String userId, List<Dish> dishes) => _cache.put(
      _dishesKey(userId), dishes.map((dish) => dish.toMap()).toList());

  List<Dish> readDishes(String userId) {
    final value = _cache.get(_dishesKey(userId));
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((row) => Dish.fromMap(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<void> cacheRecipes(String userId, List<Recipe> recipes) {
    final rows = recipes.map((recipe) {
      return {
        ...recipe.toMap(),
        if (recipe.ingredient != null)
          'ingredients': recipe.ingredient!.toMap(),
      };
    }).toList(growable: false);
    return _cache.put(_recipesKey(userId), rows);
  }

  List<Recipe> readRecipes(String userId) {
    final value = _cache.get(_recipesKey(userId));
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((row) => Recipe.fromMap(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<void> cacheOcrText(String text) => _temporary.put(_ocrKey, text);

  String readOcrText() => _temporary.get(_ocrKey, defaultValue: '') as String;

  Future<void> clearTemporaryData() => _temporary.clear();

  static String _dishesKey(String userId) => '${userId}_dishes';
  static String _recipesKey(String userId) => '${userId}_recipes';
}
