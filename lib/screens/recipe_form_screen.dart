import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../utils/baking_ingredients.dart';
import '../core/theme.dart';
import '../widgets/smart_ingredient_field.dart';

class RecipeFormScreen extends StatefulWidget {
  const RecipeFormScreen({super.key});

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  String category = 'Cake';
  int bakingTime = 0;
  int yieldAmount = 1;
  String difficulty = 'Medium';
  double baseWeight = 0;
  
  List<RecipeIngredient> ingredients = [];

  void _addIngredient() {
    setState(() {
      ingredients.add(RecipeIngredient(
        ingredientId: const Uuid().v4(),
        name: '',
        quantity: 0,
        unit: 'g',
      ));
    });
  }

  void _removeIngredient(int index) {
    setState(() {
      ingredients.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Recipe'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                context.read<RecipeProvider>().addRecipe(Recipe(
                  id: const Uuid().v4(),
                  name: name,
                  baseRecipeWeight: baseWeight,
                  ingredients: ingredients,
                  category: category,
                  bakingTime: bakingTime,
                  yieldAmount: yieldAmount,
                  difficultyLevel: difficulty,
                ));
                Navigator.pop(context);
              }
            },
          )
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Recipe Name'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
              onSaved: (v) => name = v!,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: ['Cake', 'Cookie', 'Bread', 'Pastry', 'Other']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => category = v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: difficulty,
                    decoration: const InputDecoration(labelText: 'Difficulty'),
                    items: ['Easy', 'Medium', 'Hard']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => difficulty = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Baking Time (mins)'),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v != null && v.isNotEmpty) {
                        final val = int.tryParse(v);
                        if (val != null && val < 0) return '>= 0';
                      }
                      return null;
                    },
                    onSaved: (v) => bakingTime = int.tryParse(v ?? '0') ?? 0,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Yield Amount'),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      final val = int.tryParse(v);
                      if (val == null || val <= 0) return '> 0';
                      return null;
                    },
                    onSaved: (v) => yieldAmount = int.tryParse(v ?? '1') ?? 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Base Weight (grams)'),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                final val = double.tryParse(v);
                if (val == null || val <= 0) return 'Must be > 0';
                return null;
              },
              onSaved: (v) => baseWeight = double.tryParse(v!) ?? 0,
            ),
            
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: _addIngredient,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Item'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            ...ingredients.asMap().entries.map((entry) {
              int idx = entry.key;
              RecipeIngredient item = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: SmartIngredientField(
                          controller: TextEditingController(text: item.name),
                          label: 'Search Ingredient',
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                          onChanged: (v) => item.name = v,
                          onSelected: (String selection, String category, String unitStr) {
                            setState(() {
                              item.name = selection;
                              item.unit = unitStr;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          decoration: const InputDecoration(labelText: 'Qty'),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) return '*';
                            final val = double.tryParse(v);
                            if (val == null || val <= 0) return '>0';
                            return null;
                          },
                          onChanged: (v) => item.quantity = double.tryParse(v) ?? 0,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          key: ValueKey('${idx}_${item.unit}'),
                          initialValue: item.unit,
                          decoration: const InputDecoration(labelText: 'Unit'),
                          onChanged: (v) => item.unit = v,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeIngredient(idx),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            
            if (ingredients.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: Text('No ingredients added yet.', style: TextStyle(color: AppColors.textMutedDark)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
