import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';

import '../models/ingredient.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../providers/inventory_provider.dart';
import '../utils/baking_ingredients.dart';
import '../core/theme.dart';
import 'smart_ingredient_field.dart';
import '../services/ai_scanner_service.dart';

class AddIngredientSheet extends StatefulWidget {
  const AddIngredientSheet({super.key});

  @override
  State<AddIngredientSheet> createState() => _AddIngredientSheetState();
}

class _AddIngredientSheetState extends State<AddIngredientSheet> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  String category = 'Flour';
  double quantity = 0;
  String unit = 'g';
  double price = 0;

  final TextEditingController _qtyController = TextEditingController(text: '0');
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  bool _isScanning = false;
  
  @override
  void dispose() {
    _qtyController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _scanBill() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    setState(() => _isScanning = true);
    try {
      final result = await AIScannerService.scanBill(File(pickedFile.path));
      if (result != null) {
        setState(() {
          _nameController.text = result['name']?.toString() ?? '';
          name = _nameController.text;
          
          if (result['quantity'] != null) {
            quantity = (result['quantity'] as num).toDouble();
            _qtyController.text = quantity.toString();
          }
          
          if (result['price'] != null) {
            price = (result['price'] as num).toDouble();
            _priceController.text = price.toString();
          }
          
          if (result['unit'] != null) {
            String u = result['unit'].toString().toLowerCase();
            if (['g', 'kg', 'ml', 'l', 'pieces', 'boxes', 'tsp', 'tbsp'].contains(u)) {
              if (u == 'l') u = 'L';
              unit = u;
            }
          }
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bill scanned successfully!'), backgroundColor: AppColors.successGreen),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error scanning bill: $e'), backgroundColor: AppColors.errorRed),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  void _incrementQty() {
    setState(() {
      quantity += 100;
      _qtyController.text = quantity.toString();
    });
  }

  void _decrementQty() {
    if (quantity >= 100) {
      setState(() {
        quantity -= 100;
        _qtyController.text = quantity.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 5,
          )
        ],
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Add Ingredient', style: Theme.of(context).textTheme.headlineMedium),
                  if (_isScanning)
                    const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryAccent),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: _scanBill,
                      icon: const Icon(Icons.document_scanner_rounded, size: 18),
                      label: const Text('Scan Bill'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent.withValues(alpha: 0.1),
                        foregroundColor: AppColors.primaryAccent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                ],
              ).animate().fadeIn().slideY(begin: 0.1),
              const SizedBox(height: 24),
              
              // Smart Animated Autocomplete
              SmartIngredientField(
                controller: _nameController,
                label: 'Ingredient Name (e.g. Flour)',
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                onSelected: (selectedName, selectedCategory, selectedUnit) {
                  setState(() {
                    name = selectedName;
                    
                    // only update if valid categories to avoid dropdown errors
                    if (BakingIngredientsDB.categories.map((c)=>c.category).contains(selectedCategory)) {
                       category = selectedCategory;
                    }
                    if (['g', 'kg', 'ml', 'L', 'pieces', 'boxes', 'tsp', 'tbsp'].contains(selectedUnit)) {
                       unit = selectedUnit;
                    }
                  });
                },
              ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.1),
              
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      dropdownColor: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      items: BakingIngredientsDB.categories
                          .map((c) => DropdownMenuItem(value: c.category, child: Text(c.category, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => setState(() => category = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: unit,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      dropdownColor: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      items: ['g', 'kg', 'ml', 'L', 'pieces', 'boxes', 'tsp', 'tbsp']
                          .map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => setState(() => unit = v!),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
              
              const SizedBox(height: 16),
              TextFormField(
                controller: _qtyController,
                decoration: const InputDecoration(labelText: 'Total Quantity Added'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  final val = double.tryParse(v);
                  if (val == null || val <= 0) return 'Must be > 0';
                  return null;
                },
                onChanged: (v) => quantity = double.tryParse(v) ?? 0,
                onSaved: (v) => quantity = double.tryParse(v!) ?? 0,
              ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1),
              
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price (₹) (Optional)'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v != null && v.isNotEmpty) {
                    final val = double.tryParse(v);
                    if (val != null && val < 0) return 'Cannot be negative';
                  }
                  return null;
                },
                onChanged: (v) => price = double.tryParse(v) ?? 0,
                onSaved: (v) => price = double.tryParse(v ?? '0') ?? 0,
              ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1),
              
              const SizedBox(height: 32),
              ElevatedButton(
                style: AppButtonStyles.primary(),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    // Fallback to nameController if not selected from dropdown
                    if (name.isEmpty) name = _nameController.text;
                    
                    IngredientTransaction initialTransaction = IngredientTransaction(
                      type: 'Added',
                      amount: quantity,
                      date: DateTime.now(),
                    );
                    
                    context.read<InventoryProvider>().addIngredient(Ingredient(
                      id: const Uuid().v4(),
                      name: name,
                      category: category,
                      quantityAvailable: quantity,
                      unit: unit,
                      purchasePrice: price,
                      totalStockAdded: quantity,
                      totalStockUsed: 0,
                      history: [initialTransaction],
                    ));
                    Navigator.pop(context);
                  }
                },
                child: const Text('Save to Inventory', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ).animate().fadeIn(delay: 500.ms).scale(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

}
