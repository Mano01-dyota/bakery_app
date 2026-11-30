import 'package:flutter/material.dart';
import '../../core/theme.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  Widget _buildHelpItem(String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.premiumLight,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryAccent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(color: AppColors.textMutedDark, height: 1.4)),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Help Center', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How can we help you today?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 24),
            _buildHelpItem(
              'Inventory Basics', 
              'Add all your raw materials to the inventory. When you create orders, the system automatically deducts ingredients based on the recipe calculations.', 
              Icons.inventory_2_rounded
            ),
            _buildHelpItem(
              'Creating Recipes', 
              'A recipe defines the exact amount of each ingredient needed. You can create a master recipe (e.g. for 1kg) and the system will automatically scale the costs for any size.', 
              Icons.restaurant_menu_rounded
            ),
            _buildHelpItem(
              'Understanding Costing', 
              'The system calculates the ingredient cost dynamically. It also adds your packaging cost, labour, electricity, and tax to give you a true minimum selling price. Finally, you can add your profit margin.', 
              Icons.calculate_rounded
            ),
            _buildHelpItem(
              'Managing Orders', 
              'Create orders for customers. Set pickup or delivery dates. When you change an order status to Fulfilled or Delivered, the inventory gets deducted immediately.', 
              Icons.shopping_bag_rounded
            ),
            _buildHelpItem(
              'Reading Reports', 
              'The Analytics screen tracks your revenue, profit, and top sellers over time. The Inventory Usage report tells you exactly how much of each ingredient was consumed in a specific timeframe.', 
              Icons.analytics_rounded
            ),
          ],
        ),
      ),
    );
  }
}
