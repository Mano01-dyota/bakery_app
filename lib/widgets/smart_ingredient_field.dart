import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/inventory_provider.dart';
import '../utils/baking_ingredients.dart';
import '../core/theme.dart';

class SmartIngredientField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final Function(String name, String category, String unit) onSelected;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;

  const SmartIngredientField({
    super.key,
    this.controller,
    required this.label,
    required this.onSelected,
    this.onChanged,
    this.validator,
  });

  @override
  State<SmartIngredientField> createState() => _SmartIngredientFieldState();
}

class _SmartIngredientFieldState extends State<SmartIngredientField> {
  final FocusNode _focusNode = FocusNode();
  late TextEditingController _controller;
  List<String> _recentIngredients = [];

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _loadRecents();
  }
  
  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadRecents() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _recentIngredients = prefs.getStringList('recent_ingredients') ?? [];
    });
  }

  Future<void> _saveRecent(String ingredient) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> recents = prefs.getStringList('recent_ingredients') ?? [];
    recents.remove(ingredient);
    recents.insert(0, ingredient);
    if (recents.length > 5) recents = recents.sublist(0, 5);
    await prefs.setStringList('recent_ingredients', recents);
    _loadRecents();
  }

  List<String> _getSuggestions(String query, BuildContext context) {
    // 1. Get Master DB items
    List<String> masterItems = BakingIngredientsDB.getAllItems();
    
    // 2. Get Custom Inventory items (lowercase names to avoid duplicates)
    final inventory = context.read<InventoryProvider>().ingredients;
    for (var item in inventory) {
      if (!masterItems.map((e) => e.toLowerCase()).contains(item.name.toLowerCase())) {
        masterItems.add(item.name);
      }
    }

    if (query.isEmpty) {
      return _recentIngredients;
    }

    return masterItems.where((item) => item.toLowerCase().contains(query.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: _controller,
      focusNode: _focusNode,
      optionsBuilder: (TextEditingValue textEditingValue) {
        return _getSuggestions(textEditingValue.text, context);
      },
      onSelected: (String selection) {
        _saveRecent(selection);
        String category = BakingIngredientsDB.getCategoryFor(selection);
        String unit = BakingIngredientsDB.getDefaultUnit(selection);
        
        // If it's a custom inventory item, pull its exact category/unit
        final invItem = context.read<InventoryProvider>().ingredients.where((i) => i.name.toLowerCase() == selection.toLowerCase()).firstOrNull;
        if (invItem != null) {
          category = invItem.category;
          unit = invItem.unit;
        }

        widget.onSelected(selection, category, unit);
      },
      fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            labelText: widget.label,
            prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.primary),
          ),
          validator: widget.validator,
          onFieldSubmitted: (v) => onEditingComplete(),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width - 48, // matching padding
              margin: const EdgeInsets.only(top: 8),
              constraints: const BoxConstraints(maxHeight: 250),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface, // Matches theme surface
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, spreadRadius: 2)
                ],
                border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3), width: 1),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: options.length,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  final String option = options.elementAt(index);
                  bool isRecent = _recentIngredients.contains(option) && _controller.text.isEmpty;
                  IconData icon = isRecent ? Icons.history : BakingIngredientsDB.getIconFor(option);
                  
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isRecent ? Theme.of(context).colorScheme.surfaceVariant : Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      child: Icon(icon, color: isRecent ? Colors.grey : Theme.of(context).colorScheme.primary, size: 20),
                    ),
                    title: Text(option, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                    subtitle: Text(isRecent ? 'Recently used' : BakingIngredientsDB.getCategoryFor(option), style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    onTap: () {
                      onSelected(option);
                    },
                    hoverColor: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  ).animate().fadeIn(delay: (20 * index).ms).slideX(begin: 0.1);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
