import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../providers/inventory_provider.dart';
import '../models/ingredient.dart';
import '../core/theme.dart';

class IngredientDetailScreen extends StatefulWidget {
  final String ingredientId;

  const IngredientDetailScreen({super.key, required this.ingredientId});

  @override
  State<IngredientDetailScreen> createState() => _IngredientDetailScreenState();
}

class _IngredientDetailScreenState extends State<IngredientDetailScreen> {
  void _showModifyStockModal(BuildContext context, Ingredient item, bool isAdding) {
    double amount = 0;
    final _formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24, right: 24, top: 24,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(isAdding ? 'Add Stock' : 'Reduce Stock', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextFormField(
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Amount in ${item.unit}',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.6),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                    onSaved: (v) => amount = double.tryParse(v!) ?? 0,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isAdding ? Colors.green.shade400 : Colors.red.shade400,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        
                        final provider = context.read<InventoryProvider>();
                        
                        IngredientTransaction transaction = IngredientTransaction(
                          type: isAdding ? 'Added' : 'Reduced',
                          amount: amount,
                          date: DateTime.now(),
                        );
                        
                        List<IngredientTransaction> newHistory = List.from(item.history)..insert(0, transaction);
                        
                        final updatedItem = item
                          ..quantityAvailable = isAdding ? (item.quantityAvailable + amount) : (item.quantityAvailable - amount)
                          ..history = newHistory;
                          
                        if (isAdding) {
                          updatedItem.totalStockAdded += amount;
                        } else {
                          updatedItem.totalStockUsed += amount;
                        }
                        
                        if (updatedItem.quantityAvailable < 0) updatedItem.quantityAvailable = 0;
                        
                        provider.updateIngredient(updatedItem);
                        Navigator.pop(context);
                      }
                    },
                    child: Text(isAdding ? 'Confirm Add' : 'Confirm Reduce', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Ingredient Details'),
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          final item = provider.ingredients.firstWhere((i) => i.id == widget.ingredientId, orElse: () => Ingredient(id: '', name: 'Not Found', category: '', quantityAvailable: 0, unit: '', purchasePrice: 0));
          
          if (item.id.isEmpty) return const Center(child: Text('Ingredient removed'));

          double fillPercentage = item.totalStockAdded > 0 ? (item.quantityAvailable / item.totalStockAdded) : 0.0;
          if (fillPercentage > 1.0) fillPercentage = 1.0;
          if (fillPercentage < 0.0) fillPercentage = 0.0;
          Color progressColor = Colors.green;
          if (fillPercentage < 0.3) progressColor = Colors.red;
          else if (fillPercentage < 0.6) progressColor = Colors.orange;

          return Column(
            children: [
              // Top Details Card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: AppTheme.glassDecoration(context),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primaryAccent.withValues(alpha: 0.2),
                      child: Text(item.name[0], style: TextStyle(fontSize: 24, color: Theme.of(context).textTheme.headlineLarge?.color, fontWeight: FontWeight.bold)),
                    ).animate().scale(),
                    const SizedBox(height: 16),
                    Text(item.name, style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text('${item.quantityAvailable.toStringAsFixed(1)} ${item.unit} Available', style: const TextStyle(fontSize: 18, color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    
                    const SizedBox(height: 24),
                    // Progress Bar
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: [
                            Container(
                              height: 12,
                              width: double.infinity,
                              decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
                            ),
                            AnimatedContainer(
                              duration: 500.ms,
                              curve: Curves.easeOutCubic,
                              height: 12,
                              width: constraints.maxWidth * fillPercentage,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [progressColor.withOpacity(0.6), progressColor]),
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: [BoxShadow(color: progressColor.withOpacity(0.4), blurRadius: 8)],
                                border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white24 : Colors.black12),
                              ),
                            ),
                          ],
                        );
                      }
                    ).animate().fadeIn(delay: 300.ms),
                    const SizedBox(height: 24),
                    
                    // Stock Summaries
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryColumn(context, 'Total Added', '${item.totalStockAdded.toStringAsFixed(1)} ${item.unit}'),
                        _buildSummaryColumn(context, 'Total Used', '${item.totalStockUsed.toStringAsFixed(1)} ${item.unit}'),
                      ],
                    )
                  ],
                ),
              ).animate().slideY(begin: -0.1),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade400,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        onPressed: () => _showModifyStockModal(context, item, false),
                        icon: const Icon(Icons.remove, color: Colors.white),
                        label: const Text('Reduce', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade400,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        onPressed: () => _showModifyStockModal(context, item, true),
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text('Add Stock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 24),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Align(alignment: Alignment.centerLeft, child: Text('Transaction History', style: Theme.of(context).textTheme.titleLarge)),
              ),
              const SizedBox(height: 8),

              // Timeline
              Expanded(
                child: item.history.isEmpty 
                  ? const Center(child: Text('No transaction history yet.'))
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: item.history.length,
                      itemBuilder: (context, index) {
                        final tx = item.history[index];
                        bool isAdd = tx.type == 'Added';
                        final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');
                        
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isAdd ? Colors.green.shade100 : Colors.red.shade100,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isAdd ? Icons.arrow_downward : Icons.arrow_upward,
                                    color: isAdd ? Colors.green : Colors.red,
                                    size: 16,
                                  ),
                                ),
                                if (index != item.history.length - 1)
                                  Container(width: 2, height: 40, color: Colors.grey.shade300),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: AppTheme.glassDecoration(context, radius: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(isAdd ? 'Stock Added' : 'Stock Reduced', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        Text(dateFormat.format(tx.date), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      ],
                                    ),
                                    Text(
                                      '${isAdd ? '+' : '-'}${tx.amount} ${item.unit}',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isAdd ? Colors.green : Colors.red),
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1);
                      },
                    ),
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryColumn(BuildContext context, String title, String value) {
    return Column(
      children: [
        Text(title, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}
