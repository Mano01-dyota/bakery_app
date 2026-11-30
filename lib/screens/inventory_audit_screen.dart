import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/inventory_provider.dart';
import '../core/theme.dart';
import '../widgets/premium_page_background.dart';

class InventoryAuditScreen extends StatelessWidget {
  const InventoryAuditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PremiumPageBackground(
      heroImage: '', // No hero image for child pages
      title: 'Full',
      subtitle: 'Inventory Audit',
      gradient: AppGradients.premiumGold,
      floatingIcons: const [Icons.inventory_rounded, Icons.analytics_rounded, Icons.receipt_long_rounded],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Consumer<InventoryProvider>(
                builder: (context, inventory, child) {
                  final items = inventory.ingredients;
                  if (items.isEmpty) {
                    return const Center(child: Text('No inventory data available.'));
                  }

                  // Find most and least used
                  var sortedItems = items.toList()..sort((a, b) => b.totalStockUsed.compareTo(a.totalStockUsed));
                  final mostUsed = sortedItems.first;
                  final leastUsed = sortedItems.last;
                  
                  // Find low stock items
                  final lowStockItems = items.where((i) {
                    return (i.quantityAvailable / (i.totalStockAdded == 0 ? 1 : i.totalStockAdded)) < 0.3;
                  }).toList();

                  // Generate verbal report
                  String reportText = 'The inventory is currently tracking ${items.length} unique raw materials.\n\n';
                  reportText += 'Your most heavily consumed ingredient is ${mostUsed.name}, with a total usage of ${mostUsed.totalStockUsed.toStringAsFixed(1)} ${mostUsed.unit}.\n\n';
                  if (leastUsed.totalStockUsed == 0) {
                    reportText += '${leastUsed.name} has not been consumed at all, meaning it is currently your least used material.\n\n';
                  } else {
                    reportText += 'Conversely, ${leastUsed.name} is your least consumed item at just ${leastUsed.totalStockUsed.toStringAsFixed(1)} ${leastUsed.unit}.\n\n';
                  }

                  if (lowStockItems.isEmpty) {
                    reportText += 'All stock levels are currently stable with no critical shortages detected.';
                  } else {
                    reportText += 'Warning: The following items are critically low and require immediate restocking:\n';
                    for (var item in lowStockItems) {
                      reportText += '• ${item.name} (${item.quantityAvailable.toStringAsFixed(1)} ${item.unit} remaining)\n';
                    }
                  }

                  List<BarChartGroupData> barGroups = [];
                  for (int i = 0; i < sortedItems.length && i < 6; i++) {
                    barGroups.add(
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: sortedItems[i].totalStockUsed,
                            color: AppColors.primaryAccent,
                            width: 16,
                            borderRadius: BorderRadius.circular(4),
                          )
                        ],
                      )
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: AppTheme.glassDecoration(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Consumption Graph (Top 6)', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 32),
                            SizedBox(
                              height: 200,
                              child: BarChart(
                                BarChartData(
                                  gridData: const FlGridData(show: false),
                                  titlesData: FlTitlesData(
                                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          if (value.toInt() < sortedItems.length && value.toInt() < 6) {
                                            String name = sortedItems[value.toInt()].name;
                                            if (name.length > 5) name = '${name.substring(0, 5)}..';
                                            return Padding(
                                              padding: const EdgeInsets.only(top: 8.0),
                                              child: Text(name, style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10)),
                                            );
                                          }
                                          return const SizedBox();
                                        },
                                      ),
                                    ),
                                  ),
                                  borderData: FlBorderData(show: false),
                                  barGroups: barGroups,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: AppTheme.glassDecoration(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Detailed Report', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 16),
                            Text(
                              reportText,
                              style: Theme.of(context).textTheme.bodyLarge!.copyWith(height: 1.6),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
