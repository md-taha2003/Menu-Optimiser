import 'package:flutter/foundation.dart';

import '../models/analytics_snapshot.dart';
import '../models/dish.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../services/database_service.dart';
import '../services/local_storage_service.dart';
import '../utils/app_exception.dart';
import '../utils/cost_calculations.dart';

class MenuProvider extends ChangeNotifier {
  MenuProvider(this._database, this._localStorage);

  final DatabaseService _database;
  final LocalStorageService _localStorage;

  List<Dish> _dishes = const [];
  List<Recipe> _recipes = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  String? _loadedUserId;

  List<Dish> get dishes => List.unmodifiable(_dishes);
  List<Recipe> get recipes => List.unmodifiable(_recipes);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  AnalyticsSnapshot get analytics =>
      CostCalculations.analytics(_dishes, _recipes);

  List<Recipe> recipesForDish(String dishId) =>
      _recipes.where((recipe) => recipe.dishId == dishId).toList();

  Future<void> load() async {
    final userId = _database.currentUserId;
    if (userId == null) return;
    if (_loadedUserId != userId) {
      _loadedUserId = userId;
      _dishes = _localStorage.readDishes(userId);
      _recipes = _localStorage.readRecipes(userId);
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _database.fetchDishes(),
        _database.fetchRecipes(),
      ]);
      _dishes = results[0] as List<Dish>;
      _recipes = results[1] as List<Recipe>;
      await Future.wait([
        _localStorage.cacheDishes(userId, _dishes),
        _localStorage.cacheRecipes(userId, _recipes),
      ]);
    } catch (error) {
      _error = readableError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveDishes(List<Dish> dishes) async {
    final userId = _database.currentUserId;
    if (userId == null) return false;
    _isSaving = true;
    _error = null;
    notifyListeners();
    try {
      final saved = await _database.saveDishes(dishes);
      final savedIds = saved.map((dish) => dish.id).toSet();
      _dishes = [
        ..._dishes.where((dish) => !savedIds.contains(dish.id)),
        ...saved,
      ]..sort((a, b) => a.name.compareTo(b.name));
      await _localStorage.cacheDishes(userId, _dishes);
      return true;
    } catch (error) {
      _error = readableError(error);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> addIngredient({
    required String dishId,
    required Ingredient ingredient,
    required double quantityUsed,
  }) async {
    final userId = _database.currentUserId;
    if (userId == null) return false;
    _isSaving = true;
    _error = null;
    notifyListeners();
    try {
      final recipe = await _database.addIngredientToDish(
        dishId: dishId,
        ingredient: ingredient,
        quantityUsed: quantityUsed,
      );
      _recipes = [..._recipes, recipe];
      await _localStorage.cacheRecipes(userId, _recipes);
      return true;
    } catch (error) {
      _error = readableError(error);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
