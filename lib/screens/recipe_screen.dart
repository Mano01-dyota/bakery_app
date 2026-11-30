import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../providers/inventory_provider.dart';
import '../core/theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/premium_page_background.dart';
import '../widgets/tour_tooltip.dart';
import '../providers/settings_provider.dart';
import 'recipe_details_screen.dart';

class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key});

  double _calculateSellingPrice(Recipe recipe, InventoryProvider inventory) {
    double totalIngredientCost = 0;
    for (var recipeIngredient in recipe.ingredients) {
      double reqQty = (recipe.targetQuantity / (recipe.baseRecipeWeight > 0 ? recipe.baseRecipeWeight : 1.0)) * recipeIngredient.quantity;
      
      double purchasePrice = recipeIngredient.purchasePrice;
      double purchaseQty = recipeIngredient.purchaseQuantity;

      if (purchasePrice == 0 || purchaseQty == 0) {
        try {
          final invItem = inventory.ingredients.firstWhere(
            (i) => i.name.toLowerCase() == recipeIngredient.name.toLowerCase(),
          );
          purchasePrice = invItem.purchasePrice;
          purchaseQty = invItem.quantityAvailable > 0 ? invItem.quantityAvailable : 1000.0;
        } catch (_) {
          purchasePrice = 0;
          purchaseQty = 1000.0;
        }
      }

      if (purchaseQty > 0) {
        totalIngredientCost += (reqQty / purchaseQty) * purchasePrice;
      }
    }

    double electricityHoursTotal = recipe.electricityHours + (recipe.electricityMinutes / 60.0);
    double electricityCostComputed = (recipe.ovenWatts * electricityHoursTotal * recipe.electricityRate) / 1000.0;
    double packagingCostTotal = recipe.cakeBoxCost + recipe.cakeBoardCost + recipe.ribbonCost + recipe.stickersCost;
    double subtotal = totalIngredientCost + packagingCostTotal + electricityCostComputed + recipe.deliveryCost + recipe.laborCost;
    double taxAmount = subtotal * (recipe.taxPercentage / 100.0);
    double totalCost = subtotal + taxAmount;
    double profitAmount = totalCost * (recipe.profitMarginPercentage / 100.0);
    
    return totalCost + profitAmount;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return PremiumPageBackground(
      heroImage: AppIllustrations.recipe,
      title: 'Production',
      subtitle: 'Calculators',
      gradient: AppGradients.premiumGold,
      floatingIcons: const [Icons.menu_book_rounded, Icons.calculate_rounded, Icons.cookie_rounded, Icons.science_rounded, Icons.restaurant_menu_rounded],
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 110.0),
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.primaryAccent,
          foregroundColor: Colors.white,
          elevation: 8,
          onPressed: () async {
            final newRecipe = Recipe(
              id: const Uuid().v4(),
              name: 'New Product',
              baseRecipeWeight: 1000.0,
              targetQuantity: 1000.0,
              ingredients: [],
              ovenWatts: 2000.0,
              electricityHours: 0,
              electricityMinutes: 30,
              electricityRate: 8.0,
              cakeBoxCost: 0.0,
              cakeBoardCost: 0.0,
              ribbonCost: 0.0,
              stickersCost: 0.0,
            );
            await context.read<RecipeProvider>().addRecipe(newRecipe);
            
            if (context.mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RecipeDetailsScreen(recipe: newRecipe),
                ),
              );
            }
          },
          icon: const Icon(Icons.add_chart_rounded),
          label: Text('New Calculator', style: (Theme.of(context).textTheme.bodyLarge!).copyWith(fontWeight: FontWeight.bold, color: AppColors.deepCharcoal)),
        ).animate().scale(delay: 400.ms, curve: AppAnimations.defaultCurve),
      ),
      slivers: [
        Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            return SliverToBoxAdapter(
              child: TourTooltip(
                isVisible: !settingsProvider.settings.hasSeenRecipeTour,
                title: 'Costing & Recipe Calculators',
                description: 'Create products, add ingredients to them to calculate exact costs, electricity overheads, and packaging. Determine profit margins easily.',
                onDismiss: () async {
                  final s = settingsProvider.settings;
                  s.hasSeenRecipeTour = true;
                  await settingsProvider.updateSettings(s);
                },
              ),
            );
          },
        ),
        Consumer2<RecipeProvider, InventoryProvider>(
          builder: (context, recipeProvider, inventoryProvider, child) {
            if (recipeProvider.recipes.isEmpty) {
              return SliverFillRemaining(
                child: const EmptyStateView(
                  title: 'No Calculators Yet',
                  message: 'Set up your first production calculator below.',
                  icon: Icons.calculate_outlined,
                ).animate().fadeIn(),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final recipe = recipeProvider.recipes[index];
                    final ratio = recipe.baseRecipeWeight > 0 
                        ? recipe.targetQuantity / recipe.baseRecipeWeight 
                        : 1.0;
                    final sellingPrice = _calculateSellingPrice(recipe, inventoryProvider);

                    return Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      decoration: AppTheme.glassDecoration(context),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RecipeDetailsScreen(recipe: recipe),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      recipe.name.isEmpty ? 'Untitled Product' : recipe.name,
                                      style: (Theme.of(context).textTheme.titleLarge!),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error, size: 24),
                                    onPressed: () => _confirmDelete(context, recipeProvider, recipe),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    _buildWeightBadge(context, 'Reference', '${recipe.baseRecipeWeight.toStringAsFixed(0)} ${recipe.baseRecipeUnit}', Icons.menu_book, AppColors.textMutedDark),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Icon(Icons.arrow_forward_rounded, color: Colors.grey, size: 16),
                                    ),
                                    _buildWeightBadge(context, 'Target', '${recipe.targetQuantity.toStringAsFixed(0)} ${recipe.targetQuantityUnit}', Icons.shopping_bag_rounded, AppColors.successGreen),
                                  ],
                                ),
                              ),
                              const Divider(height: AppSpacing.xl, thickness: 1, color: AppColors.textMutedDark),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).brightness == Brightness.dark 
                                          ? Colors.white.withValues(alpha: 0.1) 
                                          : AppColors.primaryAccent.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.balance, size: 16, color: Theme.of(context).iconTheme.color),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Scale: ${ratio.toStringAsFixed(2)}x',
                                          style: (Theme.of(context).textTheme.bodyMedium!).copyWith(
                                            color: Theme.of(context).textTheme.bodyLarge?.color, 
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text('Final Price', style: (Theme.of(context).textTheme.bodyMedium!)),
                                      Text(
                                        currencyFormat.format(sellingPrice),
                                        style: (Theme.of(context).textTheme.titleLarge!).copyWith(color: AppColors.primaryAccent, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: (100 * index).ms).slideY(begin: 0.08, curve: AppAnimations.defaultCurve);
                  },
                  childCount: recipeProvider.recipes.length,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildWeightBadge(BuildContext context, String label, String value, IconData icon, Color bgColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white : AppColors.deepCharcoal;
    final textColor = isDark ? Colors.white : AppColors.textDark;
    final labelColor = isDark ? Colors.white70 : AppColors.textMutedDark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: isDark ? 0.2 : 0.25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: bgColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: (Theme.of(context).textTheme.bodyMedium!).copyWith(color: labelColor, fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: (Theme.of(context).textTheme.bodyMedium!).copyWith(color: textColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, RecipeProvider provider, Recipe recipe) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Delete Calculator?', style: (Theme.of(context).textTheme.titleLarge!)),
        content: Text('Are you sure you want to delete the calculator for "${recipe.name}"?', style: (Theme.of(context).textTheme.bodyMedium!)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: (Theme.of(context).textTheme.bodyLarge!).copyWith(color: AppColors.textMutedDark)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () {
              provider.deleteRecipe(recipe.id);
              Navigator.pop(context);
            },
            child: Text('Delete', style: (Theme.of(context).textTheme.bodyLarge!).copyWith(color: AppColors.deepCharcoal, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
