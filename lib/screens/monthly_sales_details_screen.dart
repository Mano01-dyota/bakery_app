import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sales_provider.dart';
import '../core/theme.dart';
import '../widgets/premium_page_background.dart';

class MonthlySalesDetailsScreen extends StatelessWidget {
  const MonthlySalesDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PremiumPageBackground(
      heroImage: '', // No hero image for child pages unless needed
      title: 'Sales',
      subtitle: 'Details',
      gradient: AppGradients.premiumGold,
      floatingIcons: const [Icons.bar_chart_rounded, Icons.analytics_rounded],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Consumer<SalesProvider>(
                builder: (context, sales, child) {
                  final orders = sales.orders;
                  
                  // Group by month/year
                  Map<String, int> monthlyOrderCounts = {};
                  final months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
                  
                  for (var o in orders) {
                    String monthKey = '${months[o.orderDate.month - 1]} ${o.orderDate.year}';
                    monthlyOrderCounts[monthKey] = (monthlyOrderCounts[monthKey] ?? 0) + 1;
                  }

                  if (monthlyOrderCounts.isEmpty) {
                    return const Center(child: Text('No orders found.'));
                  }

                  return Column(
                    children: monthlyOrderCounts.entries.map((entry) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: AppTheme.glassDecoration(context),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryAccent.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.date_range_rounded, color: AppColors.primaryAccent),
                                ),
                                const SizedBox(width: 16),
                                Text(entry.key, style: Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Text('${entry.value} Orders', style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold, color: AppColors.primaryAccent)),
                          ],
                        ),
                      );
                    }).toList(),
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
