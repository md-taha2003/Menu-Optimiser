import 'dish.dart';

class DishProfitability {
  const DishProfitability({
    required this.dish,
    required this.cost,
    required this.grossProfit,
    required this.foodCostPercentage,
  });

  final Dish dish;
  final double cost;
  final double grossProfit;
  final double foodCostPercentage;

  double get marginPercentage =>
      dish.price <= 0 ? 0 : (grossProfit / dish.price) * 100;
}

class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.dishes,
    required this.averageFoodCostPercentage,
    required this.totalMenuProfitability,
  });

  final List<DishProfitability> dishes;
  final double averageFoodCostPercentage;
  final double totalMenuProfitability;

  DishProfitability? get highestMargin =>
      dishes.isEmpty ? null : dishes.reduce(_higherMargin);

  DishProfitability? get lowestMargin =>
      dishes.isEmpty ? null : dishes.reduce(_lowerMargin);

  List<DishProfitability> get highestMarginDishes {
    final sorted = [...dishes]
      ..sort((a, b) => b.marginPercentage.compareTo(a.marginPercentage));
    return sorted.take(5).toList(growable: false);
  }

  List<DishProfitability> get lowestMarginDishes {
    final sorted = [...dishes]
      ..sort((a, b) => a.marginPercentage.compareTo(b.marginPercentage));
    return sorted.take(5).toList(growable: false);
  }

  static DishProfitability _higherMargin(
    DishProfitability a,
    DishProfitability b,
  ) =>
      a.marginPercentage >= b.marginPercentage ? a : b;

  static DishProfitability _lowerMargin(
    DishProfitability a,
    DishProfitability b,
  ) =>
      a.marginPercentage <= b.marginPercentage ? a : b;
}
