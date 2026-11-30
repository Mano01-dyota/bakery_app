import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../providers/inventory_provider.dart';
import '../models/ingredient.dart';
import '../core/theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/add_ingredient_sheet.dart';
import '../widgets/premium_page_background.dart';
import '../widgets/tour_tooltip.dart';
import '../providers/settings_provider.dart';
import 'ingredient_detail_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  
  final List<String> _filters = ['All', 'Flour', 'Sugar', 'Chocolate', 'Dairy', 'Nuts', 'Others'];

  Widget _buildRestockCard(BuildContext context, Ingredient item) {
    double fillPercentage = item.totalStockAdded > 0 ? (item.quantityAvailable / item.totalStockAdded) : 0;
    
    Color bgColor = const Color(0xFFF6E8D8); // beige
    Color iconBgColor = const Color(0xFFFFD6D6); // light red
    Color textColor = AppColors.errorRed;
    String statusText = 'Critical: ${item.quantityAvailable.toStringAsFixed(1)}${item.unit} remaining';
    
    if (fillPercentage > 0.15) {
      bgColor = const Color(0xFFE4ECD8); // light green
      iconBgColor = const Color(0xFFC8DABA); 
      textColor = const Color(0xFF5B7A6C); // slate green
      statusText = 'Running low: ${item.quantityAvailable.toStringAsFixed(1)}${item.unit} left';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.water_drop_outlined, color: textColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF3B2F2F))),
                Text(statusText, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B2F2F), // Dark brown
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              minimumSize: const Size(0, 36),
            ),
            child: Text(fillPercentage > 0.15 ? 'Stock Up' : 'Order', style: const TextStyle(fontSize: 12)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<InventoryProvider, SettingsProvider>(
      builder: (context, provider, settingsProvider, child) {
        var filtered = provider.ingredients.where((i) {
          bool matchesSearch = i.name.toLowerCase().contains(_searchQuery.toLowerCase());
          bool matchesCategory = _selectedCategory == 'All' || i.category == _selectedCategory;
          return matchesSearch && matchesCategory;
        }).toList();

        var lowStock = provider.ingredients.where((i) {
          double p = i.totalStockAdded > 0 ? (i.quantityAvailable / i.totalStockAdded) : 0;
          return p < 0.3;
        }).toList();

        List<Widget> slivers = [];

        slivers.add(
          SliverToBoxAdapter(
            child: TourTooltip(
              isVisible: !settingsProvider.settings.hasSeenInventoryTour,
              title: 'Inventory Management',
              description: 'Add your ingredients here. When you create orders, the required amounts are automatically deducted from this inventory.',
              onDismiss: () async {
                final s = settingsProvider.settings;
                s.hasSeenInventoryTour = true;
                await settingsProvider.updateSettings(s);
              },
            ),
          )
        );

        slivers.add(
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search premium ingredients...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.textMutedDark),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: _filters.map((filter) {
                        bool isSelected = _selectedCategory == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(
                              filter, 
                              style: (Theme.of(context).textTheme.bodyLarge!).copyWith(
                                color: isSelected ? Colors.white : AppColors.textMutedDark,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              )
                            ),
                            selected: isSelected,
                            selectedColor: AppColors.deepCharcoal,
                            backgroundColor: AppColors.surfaceLight,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            onSelected: (bool selected) {
                              setState(() => _selectedCategory = filter);
                            },
                          ),
                        );
                      }).toList(),
                    ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
                  )
                ],
              ),
            ),
          )
        );

        if (lowStock.isNotEmpty) {
          slivers.add(
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text('✨ ', style: TextStyle(fontSize: 20)),
                            Text('Restock Suggestions', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
                          ],
                        ),
                        TextButton(
                          onPressed: (){}, 
                          child: const Text('View All', style: TextStyle(color: Color(0xFF2E5EAA), fontWeight: FontWeight.bold))
                        ),
                      ]
                    ),
                    const SizedBox(height: 8),
                    ...lowStock.take(3).map((item) => _buildRestockCard(context, item)),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.1),
            )
          );
        }

        slivers.add(
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
              child: Text('Inventory Stock', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
            ).animate().fadeIn(),
          )
        );

        if (filtered.isEmpty) {
          slivers.add(
            SliverFillRemaining(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    Image.asset(AppIllustrations.emptyPantry, height: 200).animate().fadeIn().scale(),
                    const SizedBox(height: 24),
                    Text('No Ingredients Found', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text('Your ingredient shelf is waiting to be stocked.', style: (Theme.of(context).textTheme.bodyMedium!)),
                  ],
                ),
                ),
              ),
            )
          );
        } else {
          slivers.add(
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 100),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = filtered[index];
                    double fillPercentage = item.totalStockAdded > 0 ? (item.quantityAvailable / item.totalStockAdded) : 0.0;
                    if (fillPercentage > 1.0) fillPercentage = 1.0;
                    if (fillPercentage < 0.0) fillPercentage = 0.0;
                    
                    Color progressColor = AppColors.successGreen;
                    if (fillPercentage < 0.15) progressColor = AppColors.errorRed;
                    else if (fillPercentage < 0.3) progressColor = Colors.orange;

                    String getCategoryIconPath(String category) {
                      switch (category) {
                        case 'Flour': return AppIllustrations.catFlour;
                        case 'Sugar': return AppIllustrations.catSugar;
                        case 'Chocolate': return AppIllustrations.catChocolate;
                        case 'Dairy': return AppIllustrations.catDairy;
                        case 'Nuts': return AppIllustrations.catNuts;
                        case 'Others': return AppIllustrations.catPackaging;
                        default: return AppIllustrations.catPackaging;
                      }
                    }

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => IngredientDetailScreen(ingredientId: item.id)),
                          );
                        },
                        child: Container(
                          decoration: AppTheme.glassDecoration(context).copyWith(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.3),
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        getCategoryIconPath(item.category), 
                                        fit: BoxFit.cover,
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        right: 0,
                                        height: 30,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.transparent,
                                                AppColors.surfaceLight.withValues(alpha: 0.5),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name, 
                                      style: (Theme.of(context).textTheme.titleLarge!), 
                                      maxLines: 1, 
                                      overflow: TextOverflow.ellipsis
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${item.quantityAvailable.toStringAsFixed(1)} ${item.unit} left', 
                                      style: (Theme.of(context).textTheme.bodyLarge!).copyWith(fontWeight: FontWeight.w700, fontSize: 16),
                                    ),
                                    const SizedBox(height: 8),
                                    
                                    if (fillPercentage < 0.3)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 4.0),
                                        child: Text('Low Stock Alert', style: TextStyle(color: AppColors.errorRed, fontSize: 12, fontWeight: FontWeight.bold)),
                                      ),
                                    
                                    // Animated Circular/Linear Progress 
                                    Stack(
                                      children: [
                                        Container(
                                          height: 6,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: AppColors.textMutedDark.withValues(alpha: 0.3),
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                        ),
                                        LayoutBuilder(
                                          builder: (context, constraints) {
                                            return AnimatedContainer(
                                              duration: AppAnimations.normal,
                                              curve: AppAnimations.defaultCurve,
                                              height: 6,
                                              width: constraints.maxWidth * fillPercentage,
                                              decoration: BoxDecoration(
                                                color: progressColor,
                                                borderRadius: BorderRadius.circular(3),
                                                boxShadow: [
                                                  BoxShadow(color: progressColor.withValues(alpha: 0.5), blurRadius: 4, offset: const Offset(0, 2))
                                                ]
                                              ),
                                            );
                                          }
                                        )
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: (50 * index).ms).scaleXY(begin: 0.9, curve: AppAnimations.defaultCurve);
                  },
                  childCount: filtered.length,
                ),
              )
            )
          );
        }

        return PremiumPageBackground(
          heroImage: AppIllustrations.inventory,
          title: 'Pantry &',
          subtitle: 'Stock Room',
          gradient: AppGradients.premiumGold,
          floatingIcons: const [Icons.scale_rounded, Icons.shopping_bag_rounded, Icons.shopping_basket_rounded, Icons.kitchen_rounded, Icons.cookie_rounded],
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 110.0),
            child: FloatingActionButton.extended(
              backgroundColor: AppColors.primaryAccent,
              foregroundColor: Colors.white,
              elevation: 8,
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const AddIngredientSheet(),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: Text('Add Item', style: (Theme.of(context).textTheme.bodyLarge!).copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
            ).animate().scale(delay: 500.ms, curve: AppAnimations.defaultCurve),
          ),
          slivers: slivers,
        );
      },
    );
  }
}
