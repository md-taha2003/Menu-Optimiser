import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dish.dart';
import '../providers/menu_provider.dart';
import '../providers/scan_provider.dart';
import '../utils/validators.dart';

class MenuReviewScreen extends StatefulWidget {
  const MenuReviewScreen({required this.dishes, super.key});

  final List<Dish> dishes;

  @override
  State<MenuReviewScreen> createState() => _MenuReviewScreenState();
}

class _MenuReviewScreenState extends State<MenuReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late final List<_DishFields> _fields =
      widget.dishes.map(_DishFields.new).toList();

  @override
  void dispose() {
    for (final fields in _fields) {
      fields.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final dishes = _fields.map((fields) {
      return fields.dish.copyWith(
        name: fields.name.text.trim(),
        description: fields.description.text.trim(),
        price: double.parse(fields.price.text.trim()),
      );
    }).toList(growable: false);

    final menu = context.read<MenuProvider>();
    final saved = await menu.saveDishes(dishes);
    if (!mounted) return;
    if (saved) {
      await context.read<ScanProvider>().clear();
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(menu.error ?? 'Unable to save dishes.')),
    );
  }

  void _remove(int index) {
    setState(() {
      _fields.removeAt(index).dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Review Menu')),
      body: Form(
        key: _formKey,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: _fields.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final fields = _fields[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Dish ${index + 1}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove dish',
                          onPressed: () => _remove(index),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: fields.name,
                      validator: (value) =>
                          Validators.requiredText(value, label: 'Dish name'),
                      decoration: const InputDecoration(labelText: 'Dish name'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: fields.description,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: fields.price,
                      validator: (value) =>
                          Validators.positiveNumber(value, label: 'Price'),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Price'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: menu.isSaving || _fields.isEmpty ? null : _save,
          icon: const Icon(Icons.save_outlined),
          label: Text(menu.isSaving ? 'Saving...' : 'Save Dishes'),
        ),
      ),
    );
  }
}

class _DishFields {
  _DishFields(this.dish)
      : name = TextEditingController(text: dish.name),
        description = TextEditingController(text: dish.description),
        price = TextEditingController(text: dish.price.toStringAsFixed(2));

  final Dish dish;
  final TextEditingController name;
  final TextEditingController description;
  final TextEditingController price;

  void dispose() {
    name.dispose();
    description.dispose();
    price.dispose();
  }
}
