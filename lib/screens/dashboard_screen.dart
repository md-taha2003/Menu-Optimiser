import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/menu_provider.dart';
import '../utils/formatters.dart';
import '../widgets/app_drawer.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/summary_card.dart';
import 'menu_scan_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final analytics = menu.analytics;
    final highest = analytics.highestMargin;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: menu.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const MenuScanScreen(),
                ),
              ),
              icon: const Icon(Icons.document_scanner_outlined),
              label: const Text('Scan Menu'),
            ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                SummaryCard(
                  label: 'Total dishes',
                  value: menu.dishes.length.toString(),
                  icon: Icons.restaurant_outlined,
                ),
                SummaryCard(
                  label: 'Average food cost',
                  value: Formatters.percentage(
                    analytics.averageFoodCostPercentage,
                  ),
                  icon: Icons.percent,
                ),
                SummaryCard(
                  label: 'Highest margin dish',
                  value: highest?.dish.name ?? '-',
                  icon: Icons.trending_up,
                ),
                SummaryCard(
                  label: 'Profit per full menu',
                  value: Formatters.currency(
                    analytics.totalMenuProfitability,
                  ),
                  icon: Icons.payments_outlined,
                ),
              ],
            ),
            if (menu.isLoading) ...[
              const SizedBox(height: 24),
              const LinearProgressIndicator(),
            ],
            if (menu.error != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: ErrorState(message: menu.error!, onRetry: menu.load),
              ),
            ] else if (!menu.isLoading && menu.dishes.isEmpty) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 260,
                child: EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'No menu yet',
                  message: 'Scan a menu to create your first dish list.',
                  actionLabel: 'Scan Menu',
                  onAction: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const MenuScanScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
