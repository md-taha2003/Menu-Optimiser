import '../models/analytics_snapshot.dart';
import '../models/dish.dart';
import '../models/recipe.dart';

class CostCalculations {
  const CostCalculations._();

  static double ingredientCost({
    required double packSize,
    required double packCost,
    required double quantityUsed,
  }) {
    if (packSize <= 0 || packCost < 0 || quantityUsed < 0) return 0;
    return (packCost / packSize) * quantityUsed;
  }

  static double recipeCost(Recipe recipe) {
    final ingredient = recipe.ingredient;
    if (ingredient == null) return 0;
    return ingredientCost(
      packSize: ingredient.packSize,
      packCost: ingredient.packCost,
      quantityUsed: recipe.quantityUsed,
    );
  }

  static double totalDishCost(List<Recipe> recipes) =>
      recipes.fold(0, (total, recipe) => total + recipeCost(recipe));

  static double grossProfit({
    required double sellingPrice,
    required double dishCost,
  }) =>
      sellingPrice - dishCost;

  static double foodCostPercentage({
    required double sellingPrice,
    required double dishCost,
  }) =>
      sellingPrice <= 0 ? 0 : (dishCost / sellingPrice) * 100;

  static AnalyticsSnapshot analytics(
    List<Dish> dishes,
    List<Recipe> recipes,
  ) {
    final profitability = dishes.map((dish) {
      final dishRecipes =
          recipes.where((recipe) => recipe.dishId == dish.id).toList();
      final cost = totalDishCost(dishRecipes);
      return DishProfitability(
        dish: dish,
        cost: cost,
        grossProfit: grossProfit(sellingPrice: dish.price, dishCost: cost),
        foodCostPercentage: foodCostPercentage(
          sellingPrice: dish.price,
          dishCost: cost,
        ),
      );
    }).toList(growable: false);

    final average = profitability.isEmpty
        ? 0.0
        : profitability.fold<double>(
              0,
              (total, item) => total + item.foodCostPercentage,
            ) /
            profitability.length;
    final totalProfit = profitability.fold<double>(
      0,
      (total, item) => total + item.grossProfit,
    );

    return AnalyticsSnapshot(
      dishes: profitability,
      averageFoodCostPercentage: average,
      totalMenuProfitability: totalProfit,
    );
  }
}
