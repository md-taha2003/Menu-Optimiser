import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/analytics_screen.dart';
import '../screens/ingredient_management_screen.dart';
import '../screens/menu_scan_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _open(BuildContext context, Widget? screen) {
    Navigator.pop(context);
    Navigator.popUntil(context, (route) => route.isFirst);
    if (screen != null) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => screen),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthProvider>().session?.user.email ?? '';
    return NavigationDrawer(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 32, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.restaurant_menu,
                size: 36,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Menu Optimizer',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(email, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.dashboard_outlined),
          title: const Text('Dashboard'),
          onTap: () => _open(context, null),
        ),
        ListTile(
          leading: const Icon(Icons.document_scanner_outlined),
          title: const Text('Scan menu'),
          onTap: () => _open(context, const MenuScanScreen()),
        ),
        ListTile(
          leading: const Icon(Icons.inventory_2_outlined),
          title: const Text('Ingredients'),
          onTap: () => _open(context, const IngredientManagementScreen()),
        ),
        ListTile(
          leading: const Icon(Icons.analytics_outlined),
          title: const Text('Analytics'),
          onTap: () => _open(context, const AnalyticsScreen()),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Log out'),
          onTap: () async {
            Navigator.pop(context);
            Navigator.popUntil(context, (route) => route.isFirst);
            await context.read<AuthProvider>().signOut();
          },
        ),
      ],
    );
  }
}
