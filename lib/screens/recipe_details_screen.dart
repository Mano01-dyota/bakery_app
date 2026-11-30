import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';

import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../providers/inventory_provider.dart';
import '../core/theme.dart';
import '../widgets/empty_state_view.dart';
import '../utils/baking_ingredients.dart';
import '../widgets/smart_ingredient_field.dart';
import '../services/pdf_export_service.dart';
import '../providers/settings_provider.dart';

class RecipeDetailsScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailsScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Persistent controllers for recipe metadata
  TextEditingController _nameController = TextEditingController();
  TextEditingController _refQtyController = TextEditingController();
  TextEditingController _targetQtyController = TextEditingController();
  
  // Persistent controllers for costing metadata
  TextEditingController _wattsController = TextEditingController();
  TextEditingController _hoursController = TextEditingController();
  TextEditingController _minutesController = TextEditingController();
  TextEditingController _rateController = TextEditingController();
  
  // Persistent controllers for packaging
  TextEditingController _boxController = TextEditingController();
  TextEditingController _boardController = TextEditingController();
  TextEditingController _ribbonController = TextEditingController();
  TextEditingController _stickersController = TextEditingController();
  
  // Persistent controllers for labor, tax, profit
  TextEditingController _laborController = TextEditingController();
  TextEditingController _taxController = TextEditingController();

  // Controllers for ingredients list
  List<TextEditingController> _ingredientQtyControllers = [];
  List<TextEditingController> _ingredientUnitControllers = [];

  // Controllers for ingredient costing
  List<TextEditingController> _purchaseQtyControllers = [];
  List<TextEditingController> _purchasePriceControllers = [];

  double _profitMargin = 30.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Initialize controllers with recipe details
    _nameController.text = widget.recipe.name;
    _refQtyController.text = widget.recipe.baseRecipeWeight.toStringAsFixed(0);
    _targetQtyController.text = widget.recipe.targetQuantity.toStringAsFixed(0);
    
    _wattsController.text = widget.recipe.ovenWatts.toStringAsFixed(0);
    _hoursController.text = widget.recipe.electricityHours.toString();
    _minutesController.text = widget.recipe.electricityMinutes.toString();
    _rateController.text = widget.recipe.electricityRate.toStringAsFixed(1);
    
    _boxController.text = widget.recipe.cakeBoxCost > 0 ? widget.recipe.cakeBoxCost.toStringAsFixed(2) : '';
    _boardController.text = widget.recipe.cakeBoardCost > 0 ? widget.recipe.cakeBoardCost.toStringAsFixed(2) : '';
    _ribbonController.text = widget.recipe.ribbonCost > 0 ? widget.recipe.ribbonCost.toStringAsFixed(2) : '';
    _stickersController.text = widget.recipe.stickersCost > 0 ? widget.recipe.stickersCost.toStringAsFixed(2) : '';
    
    _laborController.text = widget.recipe.laborCost > 0 ? widget.recipe.laborCost.toStringAsFixed(2) : '';
    _taxController.text = widget.recipe.taxPercentage > 0 ? widget.recipe.taxPercentage.toStringAsFixed(1) : '';
    
    _profitMargin = widget.recipe.profitMarginPercentage > 0 ? widget.recipe.profitMarginPercentage : 30.0;

    _syncIngredientControllers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _refQtyController.dispose();
    _targetQtyController.dispose();
    _wattsController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    _rateController.dispose();
    _boxController.dispose();
    _boardController.dispose();
    _ribbonController.dispose();
    _stickersController.dispose();
    _laborController.dispose();
    _taxController.dispose();

    for (var c in _ingredientQtyControllers) {
      c.dispose();
    }
    for (var c in _ingredientUnitControllers) {
      c.dispose();
    }
    for (var c in _purchaseQtyControllers) {
      c.dispose();
    }
    for (var c in _purchasePriceControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncIngredientControllers() {
    // Sync quantities
    while (_ingredientQtyControllers.length < widget.recipe.ingredients.length) {
      _ingredientQtyControllers.add(TextEditingController());
    }
    while (_ingredientQtyControllers.length > widget.recipe.ingredients.length) {
      _ingredientQtyControllers.removeLast().dispose();
    }

    // Sync units
    while (_ingredientUnitControllers.length < widget.recipe.ingredients.length) {
      _ingredientUnitControllers.add(TextEditingController());
    }
    while (_ingredientUnitControllers.length > widget.recipe.ingredients.length) {
      _ingredientUnitControllers.removeLast().dispose();
    }

    // Sync purchase quantities
    while (_purchaseQtyControllers.length < widget.recipe.ingredients.length) {
      _purchaseQtyControllers.add(TextEditingController());
    }
    while (_purchaseQtyControllers.length > widget.recipe.ingredients.length) {
      _purchaseQtyControllers.removeLast().dispose();
    }

    // Sync purchase prices
    while (_purchasePriceControllers.length < widget.recipe.ingredients.length) {
      _purchasePriceControllers.add(TextEditingController());
    }
    while (_purchasePriceControllers.length > widget.recipe.ingredients.length) {
      _purchasePriceControllers.removeLast().dispose();
    }

    // Assign text values from model
    for (int i = 0; i < widget.recipe.ingredients.length; i++) {
      final ing = widget.recipe.ingredients[i];
      _ingredientQtyControllers[i].text = ing.quantity > 0 ? ing.quantity.toStringAsFixed(1) : '';
      _ingredientUnitControllers[i].text = ing.unit;
      
      _purchaseQtyControllers[i].text = ing.purchaseQuantity > 0 ? ing.purchaseQuantity.toStringAsFixed(1) : '1000.0';
      _purchasePriceControllers[i].text = ing.purchasePrice > 0 ? ing.purchasePrice.toStringAsFixed(2) : '';
    }
  }

  void _saveRecipe() {
    context.read<RecipeProvider>().updateRecipe(widget.recipe);
  }

  void _addIngredient() {
    setState(() {
      widget.recipe.ingredients.add(
        RecipeIngredient(
          ingredientId: const Uuid().v4(),
          name: '',
          quantity: 0,
          unit: 'g',
          purchaseQuantity: 1000.0,
          purchasePrice: 0.0,
        ),
      );
      _syncIngredientControllers();
      _saveRecipe();
    });
  }

  void _removeIngredient(int index) {
    setState(() {
      widget.recipe.ingredients.removeAt(index);
      _syncIngredientControllers();
      _saveRecipe();
    });
  }



  @override
  Widget build(BuildContext context) {
    final ratio = widget.recipe.baseRecipeWeight > 0 
        ? widget.recipe.targetQuantity / widget.recipe.baseRecipeWeight 
        : 1.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Product Calculator 🍰',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryAccent,
          unselectedLabelColor: AppColors.textMutedDark,
          indicatorColor: AppColors.primaryAccent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.calculate_outlined), text: 'Quantity Recalculator'),
            Tab(icon: Icon(Icons.currency_rupee), text: 'Costing & Price'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCalculatorTab(ratio),
          _buildCostingTab(ratio),
        ],
      ),
    );
  }

  // TAB 1: RECIPE QUANTITY CALCULATOR
  Widget _buildCalculatorTab(double ratio) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Integrated Product Name Header (Option 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 24, top: 8),
          child: TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
              letterSpacing: -0.5,
            ),
            decoration: InputDecoration(
              hintText: 'Enter Product Name',
              hintStyle: TextStyle(color: AppColors.textMutedDark.withOpacity(0.5)),
              suffixIcon: Icon(Icons.edit_outlined, color: AppColors.textMutedDark.withOpacity(0.5), size: 24),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (val) {
              setState(() {
                widget.recipe.name = val.trim();
                _saveRecipe();
              });
            },
          ),
        ),

        // Single Combined Input Card for Reference & Target Quantity
        Card(
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Reference Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Reference Quantity', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                        Text('How much recipe you know', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMutedDark, fontSize: 10)),
                      ],
                    ),
                    Container(
                      width: 140,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.black12 : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white12 : Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _refQtyController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryAccent),
                              decoration: const InputDecoration(
                                hintText: '1000',
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (val) {
                                setState(() {
                                  double parsed = double.tryParse(val) ?? 0.0;
                                  if (parsed > 0) {
                                    widget.recipe.baseRecipeWeight = parsed;
                                    _saveRecipe();
                                  }
                                });
                              },
                            ),
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: widget.recipe.baseRecipeUnit,
                              icon: const Icon(Icons.arrow_drop_down, color: AppColors.textMutedDark, size: 16),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMutedDark),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    widget.recipe.baseRecipeUnit = newValue;
                                    _saveRecipe();
                                  });
                                }
                              },
                              items: ['g', 'kg', 'ml', 'L', 'cup', 'tbsp', 'tsp', 'oz', 'lbs', 'pcs']
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 4.0),
                                    child: Text(value),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Theme.of(context).dividerColor),
                ),
                
                // Target Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Target Quantity', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                        Text('How much you want to make', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMutedDark, fontSize: 10)),
                      ],
                    ),
                    Container(
                      width: 140,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.black12 : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white12 : Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _targetQtyController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryAccent),
                              decoration: const InputDecoration(
                                hintText: '750',
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (val) {
                                setState(() {
                                  double parsed = double.tryParse(val) ?? 0.0;
                                  if (parsed > 0) {
                                    widget.recipe.targetQuantity = parsed;
                                    _saveRecipe();
                                  }
                                });
                              },
                            ),
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: widget.recipe.targetQuantityUnit,
                              icon: const Icon(Icons.arrow_drop_down, color: AppColors.textMutedDark, size: 16),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMutedDark),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    widget.recipe.targetQuantityUnit = newValue;
                                    _saveRecipe();
                                  });
                                }
                              },
                              items: ['g', 'kg', 'ml', 'L', 'cup', 'tbsp', 'tsp', 'oz', 'lbs', 'pcs']
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 4.0),
                                    child: Text(value),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Ingredients Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Ingredients Recalculator List',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Ingredient Recalculator Cards (Completely Redesigned to be Spacious & Un-cramped)
        if (widget.recipe.ingredients.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            decoration: AppTheme.glassDecoration(context),
            child: const Center(
              child: Text(
                'No ingredients added yet. Tap "Add Ingredient" below to start building the calculator!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMutedDark),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.recipe.ingredients.length,
            itemBuilder: (context, index) {
              final ingredient = widget.recipe.ingredients[index];
              final calculatedQty = ingredient.quantity * ratio;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Row 1: Searchable Autocomplete Dropdown + Delete Action
                    Row(
                      children: [
                        Expanded(
                          child: SmartIngredientField(
                            controller: TextEditingController(text: ingredient.name),
                            label: 'Search Ingredient',
                            onChanged: (val) {
                              ingredient.name = val;
                              _saveRecipe();
                            },
                            onSelected: (name, category, unit) {
                              setState(() {
                                ingredient.name = name;
                                ingredient.unit = unit;
                                _syncIngredientControllers();
                                _saveRecipe();
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.errorRed, size: 22),
                          onPressed: () => _removeIngredient(index),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Row 2 & 3: Stacked layout for Original Qty, Unit, and Calculated Output Display
                    Row(
                      children: [
                        // Original Quantity input
                        Expanded(
                          child: TextFormField(
                            controller: _ingredientQtyControllers[index],
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: AppTheme.compactInputDecoration(context, 'Original Qty'),
                            onChanged: (val) {
                              setState(() {
                                ingredient.quantity = double.tryParse(val) ?? 0.0;
                                _saveRecipe();
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Unit input
                        Expanded(
                          child: TextFormField(
                            controller: _ingredientUnitControllers[index],
                            decoration: AppTheme.compactInputDecoration(context, 'Unit'),
                            textAlign: TextAlign.center,
                            onChanged: (val) {
                              setState(() {
                                ingredient.unit = val;
                                _saveRecipe();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(Icons.subdirectory_arrow_right_rounded, color: AppColors.primaryAccent, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.primaryAccent.withOpacity(0.15)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'CALCULATED:',
                                  style: TextStyle(
                                    fontSize: 12, 
                                    fontWeight: FontWeight.w900, 
                                    color: AppColors.primaryAccent,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  '${calculatedQty.toStringAsFixed(1)} ${ingredient.unit}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.primaryAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton.icon(
              onPressed: _addIngredient,
              icon: const Icon(Icons.add, color: AppColors.primaryAccent),
              label: Text(widget.recipe.ingredients.isEmpty ? 'Add Ingredient' : 'Add Another Ingredient', style: const TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.primaryAccent.withOpacity(0.5)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                backgroundColor: AppColors.primaryAccent.withOpacity(0.05),
              ),
            ),
          ),
        const SizedBox(height: 60),
      ],
    );
  }

  // TAB 2: BAKERY COSTING AND SELLING PRICE
  Widget _buildCostingTab(double ratio) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Consumer2<InventoryProvider, SettingsProvider>(
      builder: (context, inventoryProvider, settingsProvider, child) {
        double totalIngredientCost = 0;
        List<Map<String, dynamic>> computedIngredients = [];

        for (int i = 0; i < widget.recipe.ingredients.length; i++) {
          final recipeIngredient = widget.recipe.ingredients[i];
          final reqQty = recipeIngredient.quantity * ratio;

          // Attempt to load purchase data from recipeIngredient or default to inventory item
          double pPrice = recipeIngredient.purchasePrice;
          double pQty = recipeIngredient.purchaseQuantity;

          // Fallback to inventory match if local recipe details are not customized
          if (pPrice == 0 || pQty == 0) {
            try {
              final invItem = inventoryProvider.ingredients.firstWhere(
                (ing) => ing.name.toLowerCase() == recipeIngredient.name.toLowerCase(),
              );
              if (pPrice == 0) pPrice = invItem.purchasePrice;
              if (pQty == 0) pQty = invItem.quantityAvailable > 0 ? invItem.quantityAvailable : 1000.0;
            } catch (_) {}
          }

          // Safe defaults
          if (pQty <= 0) pQty = 1000.0;
          
          // Handle unit conversion for accurate costing
          double convertedPurchQty = pQty;
          if (recipeIngredient.purchaseUnit.isNotEmpty && recipeIngredient.purchaseUnit != recipeIngredient.unit) {
            convertedPurchQty = BakingIngredientsDB.convertUnit(pQty, recipeIngredient.purchaseUnit, recipeIngredient.unit, recipeIngredient.name);
          }

          if (convertedPurchQty <= 0) convertedPurchQty = 1000.0;

          double cost = (reqQty / convertedPurchQty) * pPrice;
          totalIngredientCost += cost;

          computedIngredients.add({
            'name': recipeIngredient.name.isEmpty ? 'Unnamed Ingredient' : recipeIngredient.name,
            'requiredQty': reqQty,
            'unit': recipeIngredient.unit,
            'purchaseQty': pQty,
            'purchasePrice': pPrice,
            'calculatedCost': cost,
            'index': i,
            'model': recipeIngredient,
          });
        }

        // Electricity Cost calculations
        double electricityHoursTotal = widget.recipe.electricityHours + (widget.recipe.electricityMinutes / 60.0);
        double totalElectricityCost = (widget.recipe.ovenWatts * electricityHoursTotal * widget.recipe.electricityRate) / 1000.0;

        // Packaging cost items
        double totalPackagingCost = widget.recipe.cakeBoxCost + widget.recipe.cakeBoardCost + widget.recipe.ribbonCost + widget.recipe.stickersCost;

        // Subtotals & Final Price Calculation
        double subtotal = totalIngredientCost + totalPackagingCost + totalElectricityCost + widget.recipe.deliveryCost + widget.recipe.laborCost;
        double taxAmount = subtotal * (widget.recipe.taxPercentage / 100.0);
        double totalCost = subtotal + taxAmount;
        double profitAmount = totalCost * (_profitMargin / 100.0);
        double finalSellingPrice = totalCost + profitAmount;

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            // Gorgeous glowing selling price card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryAccent, AppColors.primaryAccent.withValues(alpha: 0.5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.35),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'SUGGESTED SELLING PRICE',
                    style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currencyFormat.format(finalSellingPrice),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.0,
                      shadows: [
                        Shadow(color: Colors.black.withOpacity(0.3), offset: const Offset(0, 4), blurRadius: 12),
                      ],
                    ),
                  ).animate(key: ValueKey(finalSellingPrice)).scale(duration: 300.ms, curve: Curves.bounceOut),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Total Production Cost: ${currencyFormat.format(totalCost)}',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // INGREDIENTS PRICING BREAKDOWN
            Text('1. Ingredient Cost Breakdown', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (computedIngredients.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: AppTheme.glassDecoration(context),
                child: const Center(
                  child: Text('No ingredients found to calculate costs.', style: TextStyle(color: AppColors.textMutedDark)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: computedIngredients.length,
                itemBuilder: (context, index) {
                  final data = computedIngredients[index];
                  final idx = data['index'] as int;
                  final ingModel = data['model'] as RecipeIngredient;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: AppTheme.glassDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              data['name'],
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              currencyFormat.format(data['calculatedCost']),
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryAccent),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              'Required: ${data['requiredQty'].toStringAsFixed(1)} ${data['unit']}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            // Purchase Qty input
                            Expanded(
                              child: TextFormField(
                                controller: _purchaseQtyControllers[idx],
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: AppTheme.compactInputDecoration(context, 'Purch. Qty').copyWith(
                                  suffixIcon: PopupMenuButton<String>(
                                    initialValue: ingModel.purchaseUnit.isEmpty ? data['unit'] : ingModel.purchaseUnit,
                                    icon: Text(
                                      ingModel.purchaseUnit.isEmpty ? data['unit'] : ingModel.purchaseUnit, 
                                      style: const TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold, fontSize: 13)
                                    ),
                                    onSelected: (String newUnit) {
                                      setState(() {
                                        ingModel.purchaseUnit = newUnit;
                                        _saveRecipe();
                                      });
                                    },
                                    itemBuilder: (context) => ['g', 'kg', 'tsp', 'tbsp', 'ml', 'L', 'pieces'].map((unit) {
                                      return PopupMenuItem<String>(
                                        value: unit,
                                        child: Text(unit),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                style: const TextStyle(fontSize: 13),
                                onChanged: (val) {
                                  setState(() {
                                    ingModel.purchaseQuantity = double.tryParse(val) ?? 1000.0;
                                    _saveRecipe();
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Purchase Price input
                            Expanded(
                              child: TextFormField(
                                controller: _purchasePriceControllers[idx],
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: AppTheme.compactInputDecoration(context, 'Price (₹)'),
                                style: const TextStyle(fontSize: 13),
                                onChanged: (val) {
                                  setState(() {
                                    ingModel.purchasePrice = double.tryParse(val) ?? 0.0;
                                    _saveRecipe();
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),

            // OVEN POWER ELECTRICITY CALCULATOR
            Text('2. Oven Electricity Calculator', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.glassDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _wattsController,
                          keyboardType: TextInputType.number,
                          decoration: AppTheme.compactInputDecoration(context, 'Oven Watts'),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.ovenWatts = double.tryParse(val) ?? 2000.0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _hoursController,
                          keyboardType: TextInputType.number,
                          decoration: AppTheme.compactInputDecoration(context, 'Hours Used'),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.electricityHours = int.tryParse(val) ?? 0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _minutesController,
                          keyboardType: TextInputType.number,
                          decoration: AppTheme.compactInputDecoration(context, 'Mins Used'),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.electricityMinutes = int.tryParse(val) ?? 30;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _rateController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: AppTheme.compactInputDecoration(context, 'Rate per Unit (₹)'),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.electricityRate = double.tryParse(val) ?? 8.0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 0.8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Power Used: ${(widget.recipe.ovenWatts * electricityHoursTotal / 1000.0).toStringAsFixed(2)} kWh',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark),
                          ),
                          Text(
                            'Formula: (Watts × Hours × Rate) ÷ 1000',
                            style: TextStyle(fontSize: 10, color: AppColors.textMutedDark.withOpacity(0.8)),
                          ),
                        ],
                      ),
                      Text(
                        currencyFormat.format(totalElectricityCost),
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryAccent),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // PACKAGING COST SECTION
            Text('3. Packaging Cost Section', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.glassDecoration(context),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _boxController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Cake Box (₹)',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.cakeBoxCost = double.tryParse(val) ?? 0.0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _boardController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Cake Board (₹)',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.cakeBoardCost = double.tryParse(val) ?? 0.0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ribbonController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Ribbon (₹)',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.ribbonCost = double.tryParse(val) ?? 0.0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _stickersController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Stickers (₹)',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.stickersCost = double.tryParse(val) ?? 0.0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 0.8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Packaging Cost:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark),
                      ),
                      Text(
                        currencyFormat.format(totalPackagingCost),
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryAccent),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // OTHER INDIRECT COSTS
            Text('4. Other Indirect Costs', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.glassDecoration(context),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _laborController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Labour Cost (₹)',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.laborCost = double.tryParse(val) ?? 0.0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _taxController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Tax Percentage (%)',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          onChanged: (val) {
                            setState(() {
                              widget.recipe.taxPercentage = double.tryParse(val) ?? 0.0;
                              _saveRecipe();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // PROFIT MARGIN SLIDER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Profit Margin: ${_profitMargin.toInt()}%',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                ),
                Text(
                  '+${currencyFormat.format(profitAmount)} Profit',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryAccent),
                ),
              ],
            ),
            Slider(
              value: _profitMargin,
              min: 0,
              max: 200,
              divisions: 40,
              label: '${_profitMargin.toInt()}%',
              activeColor: AppColors.primaryAccent,
              inactiveColor: Colors.transparent,
              onChanged: (val) {
                setState(() {
                  _profitMargin = val;
                  widget.recipe.profitMarginPercentage = val;
                  _saveRecipe();
                });
              },
            ),
            const SizedBox(height: 16),

            // SUMMARY & PREMIUM PDF EXPORT BUTTON
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Ingredients Cost:', style: TextStyle(fontSize: 14)),
                      Text(currencyFormat.format(totalIngredientCost)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Packaging + Electricity:', style: TextStyle(fontSize: 14)),
                      Text(currencyFormat.format(totalPackagingCost + totalElectricityCost)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Labour & Indirect Costs:', style: TextStyle(fontSize: 14)),
                      Text(currencyFormat.format(widget.recipe.laborCost)),
                    ],
                  ),
                  if (widget.recipe.taxPercentage > 0) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tax (${widget.recipe.taxPercentage}%):', style: const TextStyle(fontSize: 14)),
                        Text(currencyFormat.format(taxAmount)),
                      ],
                    ),
                  ],
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Final Production Cost:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      Text(currencyFormat.format(totalCost), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        // Invoke our premium PDF export layout
                        await PdfExportService.exportRecipeCosting(
                          recipe: widget.recipe,
                          targetWeight: widget.recipe.targetQuantity,
                          finalPrice: finalSellingPrice,
                          totalCost: totalCost,
                          ingredientsCost: totalIngredientCost,
                          electricityCost: totalElectricityCost,
                          packagingCost: totalPackagingCost,
                          profitMargin: _profitMargin,
                          profitAmount: profitAmount,
                          settings: settingsProvider.settings,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                      label: const Text(
                        'Export Premium PDF Report',
                        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }
}

