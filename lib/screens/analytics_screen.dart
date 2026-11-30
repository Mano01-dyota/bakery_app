import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/sales_provider.dart';
import '../providers/inventory_provider.dart';
import '../models/order.dart';
import '../models/ingredient.dart';
import '../core/theme.dart';
import '../widgets/premium_page_background.dart';
import '../widgets/tour_tooltip.dart';
import '../providers/settings_provider.dart';
import 'monthly_sales_details_screen.dart';
import 'inventory_audit_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _timeframe = 'Monthly'; // Weekly, Monthly, Yearly

  @override
  Widget build(BuildContext context) {
    return PremiumPageBackground(
      heroImage: AppIllustrations.pricing,
      title: 'Business',
      subtitle: 'Analytics',
      gradient: AppGradients.premiumGold,
      floatingIcons: const [Icons.insights_rounded, Icons.bar_chart_rounded, Icons.pie_chart_rounded, Icons.trending_up_rounded],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Consumer<SettingsProvider>(
                builder: (context, settingsProvider, child) {
                  return TourTooltip(
                    isVisible: !settingsProvider.settings.hasSeenReportsTour,
                    title: 'Business Analytics',
                    description: 'View sales trends, profit distribution, and top-selling products here. Generate detailed PDF reports for accounting.',
                    onDismiss: () async {
                      final s = settingsProvider.settings;
                      s.hasSeenReportsTour = true;
                      await settingsProvider.updateSettings(s);
                    },
                  );
                },
              ),
              _buildToggle(context),
              const SizedBox(height: 24),
              _buildMetricsGrid(context),
              const SizedBox(height: 24),
              _buildChartCard(context),
              const SizedBox(height: 24),
              _buildProfitDistribution(context),
              const SizedBox(height: 24),
              _buildTopSellers(context),
              const SizedBox(height: 24),
              _buildInventoryReport(context),
              const SizedBox(height: 100),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildToggle(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: AppTheme.glassDecoration(context),
      child: Row(
        children: ['Weekly', 'Monthly', 'Yearly'].map((t) {
          bool isSelected = _timeframe == t;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _timeframe = t),
              child: AnimatedContainer(
                duration: AppAnimations.quick,
                curve: AppAnimations.defaultCurve,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryAccent : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: isSelected ? [
                    BoxShadow(color: AppColors.primaryAccent.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))
                  ] : [],
                ),
                child: Text(
                  t,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: isSelected ? Colors.white : AppColors.textMutedDark,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  DateTime _getStartDate() {
    final now = DateTime.now();
    if (_timeframe == 'Weekly') return now.subtract(const Duration(days: 7));
    if (_timeframe == 'Monthly') return DateTime(now.year, now.month - 1, now.day);
    return DateTime(now.year - 1, now.month, now.day);
  }

  Widget _buildMetricsGrid(BuildContext context) {
    return Consumer2<SalesProvider, InventoryProvider>(
      builder: (context, sales, inventory, child) {
        final startDate = _getStartDate();
        final orders = sales.orders.where((o) => o.orderDate.isAfter(startDate) || o.orderDate.isAtSameMomentAs(startDate)).toList();
        
        double totalRevenue = orders.fold(0, (sum, o) => sum + o.amount);
        int ordersFilled = orders.where((o) => o.orderStatus == 'Delivered').length;
        double opsCost = inventory.ingredients.fold(0.0, (sum, i) => sum + i.purchasePrice);

        // Find primary flour reserve
        final flours = inventory.ingredients.where((i) => i.category.toLowerCase().contains('flour') || i.name.toLowerCase().contains('flour'));
        Ingredient? primaryFlour;
        if (flours.isNotEmpty) {
          primaryFlour = flours.reduce((a, b) => a.quantityAvailable > b.quantityAvailable ? a : b);
        }

        final format = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

        return Column(
          children: [
            _buildMetricCard(
              context: context,
              icon: Icons.payments_rounded,
              title: 'TOTAL REVENUE',
              value: format.format(totalRevenue),
              badge: '+12% ~', // Mocked trend
              isPositive: true,
            ),
            const SizedBox(height: 16),
            _buildMetricCard(
              context: context,
              icon: Icons.shopping_bag_rounded,
              title: 'ORDERS FILLED',
              value: ordersFilled.toString(),
              badge: '+8% ~',
              isPositive: true,
            ),
            const SizedBox(height: 16),
            _buildMetricCard(
              context: context,
              icon: Icons.receipt_long_rounded,
              title: 'OPERATIONAL COSTS',
              value: format.format(opsCost),
              badge: '-3% ~',
              isPositive: false,
            ),
            const SizedBox(height: 16),
            _buildMetricCard(
              context: context,
              icon: Icons.inventory_2_rounded,
              title: 'FLOUR RESERVES',
              value: primaryFlour != null ? '${primaryFlour.quantityAvailable.toStringAsFixed(1)}${primaryFlour.unit}' : '0kg',
              badge: 'Healthy',
              isPositive: true,
              isNeutral: true,
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard({required BuildContext context, required IconData icon, required String title, required String value, required String badge, required bool isPositive, bool isNeutral = false}) {
    Color badgeBgColor = isNeutral ? AppColors.textMutedDark.withValues(alpha: 0.1) : (isPositive ? AppColors.successGreen.withValues(alpha: 0.2) : AppColors.errorRed.withValues(alpha: 0.2));
    Color badgeTextColor = isNeutral ? Colors.white : (isPositive ? AppColors.successGreen : AppColors.errorRed);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: AppColors.primaryAccent, size: 28),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(badge, style: TextStyle(color: badgeTextColor, fontSize: 12, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.bodySmall!.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildChartCard(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, sales, child) {
        final startDate = _getStartDate();
        final orders = sales.orders.where((o) => o.orderDate.isAfter(startDate) || o.orderDate.isAtSameMomentAs(startDate)).toList();
        
        // Group by month
        Map<int, int> monthlySales = {};
        for (var o in orders) {
          monthlySales[o.orderDate.month] = (monthlySales[o.orderDate.month] ?? 0) + 1;
        }

        List<BarChartGroupData> barGroups = [];
        int maxSales = 0;
        final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        
        if (monthlySales.isEmpty) {
          final dummySales = [1, 3, 2, 5, 9, 4, 2, 8];
          for (int i = 0; i < dummySales.length; i++) {
            barGroups.add(BarChartGroupData(x: i, barRods: [BarChartRodData(toY: dummySales[i].toDouble(), color: AppColors.primaryAccent, width: 16, borderRadius: BorderRadius.circular(4))]));
          }
          maxSales = 9;
        } else {
          int i = 0;
          for (var entry in monthlySales.entries.toList()..sort((a, b) => a.key.compareTo(b.key))) {
            barGroups.add(BarChartGroupData(x: i, barRods: [BarChartRodData(toY: entry.value.toDouble(), color: AppColors.primaryAccent, width: 16, borderRadius: BorderRadius.circular(4))]));
            if (entry.value > maxSales) maxSales = entry.value;
            i++;
          }
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Monthly Sales Orders', style: Theme.of(context).textTheme.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: AppColors.textMutedDark),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const MonthlySalesDetailsScreen()));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            return Text(value.toInt().toString(), style: const TextStyle(color: AppColors.textMutedDark, fontSize: 10));
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 && value.toInt() < months.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(months[value.toInt() % 12], style: const TextStyle(color: AppColors.textMutedDark, fontSize: 12)),
                              );
                            }
                            return const SizedBox();
                          },
                          interval: 1,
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
        );
      },
    );
  }

  Widget _buildProfitDistribution(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, sales, child) {
        final startDate = _getStartDate();
        final orders = sales.orders.where((o) => o.orderDate.isAfter(startDate) || o.orderDate.isAtSameMomentAs(startDate)).toList();
        
        double totalRevenue = orders.fold(0, (sum, o) => sum + o.amount);
        double opsCost = Provider.of<InventoryProvider>(context, listen: false).ingredients.fold(0, (sum, i) => sum + i.purchasePrice);
        double totalProfit = totalRevenue - opsCost;
        
        if (totalRevenue == 0) {
          totalRevenue = 12400;
          opsCost = 4200;
          totalProfit = totalRevenue - opsCost;
        }

        double margin = (totalProfit / totalRevenue) * 100;
        final format = NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹');

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profit Distribution', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 24),
              SizedBox(
                height: 160,
                child: Stack(
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 60,
                        startDegreeOffset: -90,
                        sections: [
                          PieChartSectionData(
                            color: AppColors.primaryAccent,
                            value: totalProfit,
                            title: '',
                            radius: 20,
                          ),
                          PieChartSectionData(
                            color: AppColors.surfaceLight,
                            value: opsCost,
                            title: '',
                            radius: 20,
                          ),
                        ],
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${margin.toStringAsFixed(0)}%', style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold)),
                          Text('Margin', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildLegendItem(context, 'Gross Revenue', format.format(totalRevenue), AppColors.primaryAccent),
              const SizedBox(height: 12),
              _buildLegendItem(context, 'Operational Cost', format.format(opsCost), AppColors.surfaceLight),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(BuildContext context, String title, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(title, style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
        Text(value, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTopSellers(BuildContext context) {
    return Consumer<SalesProvider>(
      builder: (context, sales, child) {
        final startDate = _getStartDate();
        final orders = sales.orders.where((o) => o.orderDate.isAfter(startDate) || o.orderDate.isAtSameMomentAs(startDate)).toList();
        
        Map<String, double> productSales = {};
        Map<String, String> productUnits = {};
        for (var o in orders) {
          productSales[o.productName] = (productSales[o.productName] ?? 0) + o.quantity;
          productUnits[o.productName] = o.unit;
        }

        var sortedItems = productSales.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        if (sortedItems.isEmpty) {
          sortedItems = [
            const MapEntry('Classic Sourdough', 320),
            const MapEntry('Cinnamon Swirl', 245),
            const MapEntry('Almond Croissant', 190),
            const MapEntry('Rye Bread', 150),
          ];
          productUnits = {
            'Classic Sourdough': 'pieces',
            'Cinnamon Swirl': 'pieces',
            'Almond Croissant': 'pieces',
            'Rye Bread': 'pieces',
          };
        }

        final topItems = sortedItems.take(4).toList();
        double maxSales = topItems.isNotEmpty ? topItems.first.value : 1;

        List<Color> barColors = [AppColors.primaryAccent, AppColors.successGreen, const Color(0xFFE2B4B8), const Color(0xFFC7B7A3)];

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Top Sellers', style: Theme.of(context).textTheme.titleLarge),
                  Text('View All', style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.primaryAccent, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                ],
              ),
              const SizedBox(height: 24),
              ...List.generate(topItems.length, (index) {
                var item = topItems[index];
                double percentage = item.value / maxSales;
                String unit = productUnits[item.key] ?? '';
                String displayValue = item.value % 1 == 0 ? item.value.toInt().toString() : item.value.toStringAsFixed(2);
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item.key, style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                          Text('$displayValue $unit', style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Stack(
                        children: [
                          Container(height: 6, decoration: BoxDecoration(color: AppColors.surfaceLight.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(3))),
                          FractionallySizedBox(
                            widthFactor: percentage,
                            child: Container(height: 6, decoration: BoxDecoration(color: barColors[index % barColors.length], borderRadius: BorderRadius.circular(3))),
                          ),
                        ],
                      )
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInventoryReport(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, inventory, child) {
        
        var allIngredients = List<Ingredient>.from(inventory.ingredients);
        allIngredients.sort((a, b) => b.totalStockUsed.compareTo(a.totalStockUsed));
        
        if (allIngredients.isEmpty) {
          return const SizedBox();
        }

        List<Ingredient> displayList = [];
        if (allIngredients.length >= 3) {
          displayList = [allIngredients.first, allIngredients[1], allIngredients.last];
        } else {
          displayList = allIngredients;
        }

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Inventory Usage Report', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 24),
              ...List.generate(displayList.length, (index) {
                var item = displayList[index];
                bool isLow = (item.quantityAvailable / (item.totalStockAdded == 0 ? 1 : item.totalStockAdded)) < 0.3;
                bool isHighlyUsed = index < displayList.length - 1 || displayList.length == 1;
                String usageText = isHighlyUsed ? 'Highly Used' : 'Least Used';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.primaryAccent.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: const Icon(Icons.grain_rounded, size: 24, color: AppColors.primaryAccent),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('Consumed: ${item.totalStockUsed.toStringAsFixed(1)} ${item.unit}', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(usageText, style: TextStyle(color: isHighlyUsed ? AppColors.successGreen : AppColors.errorRed, fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('Stock: ${isLow ? 'Low' : 'Stable'}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      )
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryAuditScreen()));
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primaryAccent.withValues(alpha: 0.1),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Generate Full Audit', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
