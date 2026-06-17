import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/ingredient.dart';
import '../providers/menu_provider.dart';
import '../utils/cost_calculations.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/app_drawer.dart';
import '../widgets/empty_state.dart';

class IngredientManagementScreen extends StatefulWidget {
  const IngredientManagementScreen({super.key});

  @override
  State<IngredientManagementScreen> createState() =>
      _IngredientManagementScreenState();
}

class _IngredientManagementScreenState
    extends State<IngredientManagementScreen> {
  String? _selectedDishId;

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    if (menu.dishes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ingredients')),
        drawer: const AppDrawer(),
        body: const EmptyState(
          icon: Icons.restaurant_outlined,
          title: 'No dishes available',
          message: 'Scan and save a menu before assigning ingredients.',
        ),
      );
    }

    final selectedDishId = menu.dishes.any((dish) => dish.id == _selectedDishId)
        ? _selectedDishId!
        : menu.dishes.first.id;
    final recipes = menu.recipesForDish(selectedDishId);
    final dish = menu.dishes.firstWhere((item) => item.id == selectedDishId);
    final totalCost = CostCalculations.totalDishCost(recipes);

    return Scaffold(
      appBar: AppBar(title: const Text('Ingredients')),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: selectedDishId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Dish'),
            items: menu.dishes
                .map(
                  (dish) => DropdownMenuItem(
                    value: dish.id,
                    child: Text(dish.name),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) => setState(() => _selectedDishId = value),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: Text('Dish cost: ${Formatters.currency(totalCost)}'),
              subtitle: Text(
                'Food cost: ${Formatters.percentage(
                  CostCalculations.foodCostPercentage(
                    sellingPrice: dish.price,
                    dishCost: totalCost,
                  ),
                )}',
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: menu.isSaving
                ? null
                : () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => _IngredientSheet(dishId: selectedDishId),
                    ),
            icon: const Icon(Icons.add),
            label: const Text('Assign Ingredient'),
          ),
          const SizedBox(height: 20),
          Text('Assigned ingredients',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (recipes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'No ingredients assigned yet.',
                textAlign: TextAlign.center,
              ),
            )
          else
            ...recipes.map((recipe) {
              final ingredient = recipe.ingredient;
              return Card(
                child: ListTile(
                  title: Text(ingredient?.name ?? 'Unknown ingredient'),
                  subtitle: Text(
                    '${recipe.quantityUsed.toStringAsFixed(2)} ${recipe.unit}'
                    ' used from ${ingredient?.packSize.toStringAsFixed(2)} '
                    '${ingredient?.unit} pack',
                  ),
                  trailing: Text(
                    Formatters.currency(CostCalculations.recipeCost(recipe)),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _IngredientSheet extends StatefulWidget {
  const _IngredientSheet({required this.dishId});

  final String dishId;

  @override
  State<_IngredientSheet> createState() => _IngredientSheetState();
}

class _IngredientSheetState extends State<_IngredientSheet> {
  static const _uuid = Uuid();
  static const _units = ['g', 'kg', 'ml', 'l', 'each'];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _packSize = TextEditingController();
  final _packCost = TextEditingController();
  final _quantityUsed = TextEditingController();
  String _unit = _units.first;

  @override
  void dispose() {
    _name.dispose();
    _packSize.dispose();
    _packCost.dispose();
    _quantityUsed.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ingredient = Ingredient(
      id: _uuid.v4(),
      name: _name.text.trim(),
      packSize: double.parse(_packSize.text.trim()),
      packCost: double.parse(_packCost.text.trim()),
      unit: _unit,
    );
    final saved = await context.read<MenuProvider>().addIngredient(
          dishId: widget.dishId,
          ingredient: ingredient,
          quantityUsed: double.parse(_quantityUsed.text.trim()),
        );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      final error = context.read<MenuProvider>().error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Unable to assign ingredient.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<MenuProvider>().isSaving;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          20,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Assign Ingredient',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  validator: (value) =>
                      Validators.requiredText(value, label: 'Ingredient name'),
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Ingredient name',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _packSize,
                        validator: (value) => Validators.positiveNumber(
                          value,
                          label: 'Pack size',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration:
                            const InputDecoration(labelText: 'Pack size'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _unit,
                        decoration: const InputDecoration(labelText: 'Unit'),
                        items: _units
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: Text(unit),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) =>
                            setState(() => _unit = value ?? _unit),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _packCost,
                  validator: (value) =>
                      Validators.nonNegativeNumber(value, label: 'Pack cost'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Pack cost'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _quantityUsed,
                  validator: (value) => Validators.nonNegativeNumber(
                    value,
                    label: 'Quantity used',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Quantity used ($_unit)',
                    helperText: 'Use the same unit as the pack size.',
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: saving ? null : _save,
                  child: Text(saving ? 'Saving...' : 'Save Ingredient'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
