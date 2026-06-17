import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/dish.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../utils/app_exception.dart';

class DatabaseService {
  DatabaseService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String? get currentUserId => _client.auth.currentUser?.id;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) throw const AppException('Your session has expired.');
    return user.id;
  }

  Future<List<Dish>> fetchDishes() async {
    try {
      final rows = await _client.from('dishes').select().order('name');
      return rows.map(Dish.fromMap).toList(growable: false);
    } catch (error) {
      throw AppException('Unable to load dishes.', cause: error);
    }
  }

  Future<List<Recipe>> fetchRecipes() async {
    try {
      final rows = await _client
          .from('recipes')
          .select('*, ingredients(*)')
          .order('created_at');
      return rows.map(Recipe.fromMap).toList(growable: false);
    } catch (error) {
      throw AppException('Unable to load ingredient assignments.',
          cause: error);
    }
  }

  Future<List<Dish>> saveDishes(List<Dish> dishes) async {
    if (dishes.isEmpty) return const [];
    try {
      final rows = dishes
          .map((dish) => {...dish.toMap(), 'user_id': _userId})
          .toList(growable: false);
      final saved = await _client.from('dishes').upsert(rows).select();
      return saved.map(Dish.fromMap).toList(growable: false);
    } catch (error) {
      throw AppException('Unable to save dishes.', cause: error);
    }
  }

  Future<Recipe> addIngredientToDish({
    required String dishId,
    required Ingredient ingredient,
    required double quantityUsed,
  }) async {
    try {
      final savedIngredient = await _client
          .from('ingredients')
          .insert({...ingredient.toMap(), 'user_id': _userId})
          .select()
          .single();
      final storedIngredient = Ingredient.fromMap(savedIngredient);
      final savedRecipe = await _client
          .from('recipes')
          .insert({
            'user_id': _userId,
            'dish_id': dishId,
            'ingredient_id': storedIngredient.id,
            'quantity_used': quantityUsed,
            'unit': storedIngredient.unit,
          })
          .select()
          .single();
      return Recipe.fromMap({
        ...savedRecipe,
        'ingredients': storedIngredient.toMap(),
      });
    } catch (error) {
      throw AppException('Unable to assign ingredient.', cause: error);
    }
  }
}
