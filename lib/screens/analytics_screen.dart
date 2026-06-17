import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/analytics_snapshot.dart';
import '../providers/menu_provider.dart';
import '../utils/formatters.dart';
import '../widgets/app_drawer.dart';
import '../widgets/empty_state.dart';
import '../widgets/summary_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final analytics = context.watch<MenuProvider>().analytics;
    if (analytics.dishes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analytics')),
        drawer: const AppDrawer(),
        body: const EmptyState(
          icon: Icons.analytics_outlined,
          title: 'No analytics yet',
          message: 'Add dishes and ingredients to see menu profitability.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              SummaryCard(
                label: 'Average food cost',
                value: Formatters.percentage(
                  analytics.averageFoodCostPercentage,
                ),
                icon: Icons.percent,
              ),
              SummaryCard(
                label: 'Profit per full menu',
                value: Formatters.currency(analytics.totalMenuProfitability),
                icon: Icons.payments_outlined,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _ProfitabilityList(
            title: 'Highest margin dishes',
            items: analytics.highestMarginDishes,
          ),
          const SizedBox(height: 24),
          _ProfitabilityList(
            title: 'Lowest margin dishes',
            items: analytics.lowestMarginDishes,
          ),
        ],
      ),
    );
  }
}

class _ProfitabilityList extends StatelessWidget {
  const _ProfitabilityList({required this.title, required this.items});

  final String title;
  final List<DishProfitability> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Card(
            child: ListTile(
              title: Text(item.dish.name),
              subtitle: Text(
                'Cost ${Formatters.currency(item.cost)}'
                ' | Food cost ${Formatters.percentage(
                  item.foodCostPercentage,
                )}',
              ),
              trailing: Text(
                Formatters.currency(item.grossProfit),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
