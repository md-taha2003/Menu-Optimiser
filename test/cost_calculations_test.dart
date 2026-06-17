import 'package:flutter_test/flutter_test.dart';
import 'package:menu_optimizer/models/dish.dart';
import 'package:menu_optimizer/models/ingredient.dart';
import 'package:menu_optimizer/models/recipe.dart';
import 'package:menu_optimizer/utils/cost_calculations.dart';

void main() {
  test('calculates ingredient and dish cost', () {
    const ingredient = Ingredient(
      id: 'ingredient',
      name: 'Flour',
      packSize: 1000,
      packCost: 2,
      unit: 'g',
    );
    const recipe = Recipe(
      id: 'recipe',
      dishId: 'dish',
      ingredientId: 'ingredient',
      quantityUsed: 250,
      unit: 'g',
      ingredient: ingredient,
    );

    expect(CostCalculations.recipeCost(recipe), 0.5);
    expect(CostCalculations.totalDishCost([recipe]), 0.5);
    expect(
      CostCalculations.foodCostPercentage(sellingPrice: 5, dishCost: 0.5),
      10,
    );
  });

  test('returns zero ingredient cost for an invalid pack size', () {
    expect(
      CostCalculations.ingredientCost(
        packSize: 0,
        packCost: 10,
        quantityUsed: 2,
      ),
      0,
    );
  });

  test('builds menu profitability analytics', () {
    const dish = Dish(
      id: 'dish',
      name: 'Bread',
      description: '',
      price: 5,
    );
    const ingredient = Ingredient(
      id: 'ingredient',
      name: 'Flour',
      packSize: 1000,
      packCost: 2,
      unit: 'g',
    );
    const recipe = Recipe(
      id: 'recipe',
      dishId: 'dish',
      ingredientId: 'ingredient',
      quantityUsed: 250,
      unit: 'g',
      ingredient: ingredient,
    );

    final analytics = CostCalculations.analytics([dish], [recipe]);

    expect(analytics.averageFoodCostPercentage, 10);
    expect(analytics.totalMenuProfitability, 4.5);
    expect(analytics.highestMargin?.dish.name, 'Bread');
  });
}
