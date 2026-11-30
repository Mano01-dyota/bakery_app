import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../providers/sales_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/activity_provider.dart';
import '../core/theme.dart';
import '../widgets/premium_page_background.dart';
import 'sales_screen.dart';
import '../models/order.dart';
import '../models/activity.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  double _calculateRevenue(List<AppOrder> orders, DateTime start, DateTime end) {
    return orders.where((o) => o.orderDate.isAfter(start) && o.orderDate.isBefore(end))
        .fold(0.0, (sum, o) => sum + o.amount);
  }

  String _getNextDeliveryTime(List<AppOrder> orders) {
    final now = DateTime.now();
    final todayDeliveries = orders.where((o) => 
      o.orderStatus != 'Delivered' && 
      o.orderStatus != 'Cancelled' &&
      o.deliveryDate.year == now.year &&
      o.deliveryDate.month == now.month &&
      o.deliveryDate.day == now.day &&
      o.deliveryDate.isAfter(now)
    ).toList();
    
    if (todayDeliveries.isEmpty) return 'None remaining';
    
    todayDeliveries.sort((a, b) => a.deliveryDate.compareTo(b.deliveryDate));
    final next = todayDeliveries.first;
    final diff = next.deliveryDate.difference(now);
    if (diff.inMinutes < 60) return 'Next in ${diff.inMinutes}m';
    return 'Next at ${DateFormat('h:mm a').format(next.deliveryDate)}';
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final auth = Provider.of<AuthProvider>(context);
    String rawName = auth.currentUserName ?? auth.currentUserEmail?.split('@')[0] ?? 'Chef';
    String userName = rawName.isNotEmpty 
        ? '${rawName[0].toUpperCase()}${rawName.substring(1).toLowerCase()}' 
        : 'Chef';

    final now = DateTime.now();
    final hour = now.hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning,';
    } else if (hour < 17) {
      greeting = 'Good Afternoon,';
    } else {
      greeting = 'Good Evening,';
    }

    return PremiumPageBackground(
      heroImage: AppIllustrations.dashboard,
      title: greeting,
      subtitle: '$userName!',
      gradient: AppGradients.premiumGold,
      floatingIcons: const [Icons.pie_chart_rounded, Icons.analytics_rounded, Icons.show_chart_rounded, Icons.bar_chart_rounded, Icons.cake_rounded],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // --- Weekly Revenue Card ---
              Consumer<SalesProvider>(
                builder: (context, sales, child) {
                  final currentWeekStart = now.subtract(const Duration(days: 7));
                  final lastWeekStart = currentWeekStart.subtract(const Duration(days: 7));
                  
                  final currentWeekRev = _calculateRevenue(sales.orders, currentWeekStart, now);
                  final lastWeekRev = _calculateRevenue(sales.orders, lastWeekStart, currentWeekStart);
                  
                  double growth = 0;
                  if (lastWeekRev > 0) {
                    growth = ((currentWeekRev - lastWeekRev) / lastWeekRev) * 100;
                  } else if (currentWeekRev > 0) {
                    growth = 100;
                  }
                  
                  String growthStr = growth >= 0 ? '+${growth.toStringAsFixed(1)}%' : '${growth.toStringAsFixed(1)}%';
                  Color growthColor = growth >= 0 ? AppColors.successGreen : AppColors.errorRed;

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D2419), // Dark chocolate/coffee color
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white70),
                            ),
                            Text(
                              '$growthStr vs LW',
                              style: TextStyle(color: growthColor, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'WEEKLY REVENUE',
                          style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currencyFormat.format(currentWeekRev), 
                          style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 24),
                        // Progress Bar representing growth vs a target or last week. 
                        // If growth > 0, it's full, else proportional.
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: lastWeekRev == 0 ? 1.0 : (currentWeekRev / (lastWeekRev > currentWeekRev ? lastWeekRev : currentWeekRev)),
                            minHeight: 6,
                            backgroundColor: Colors.white.withValues(alpha: 0.1),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE2D4C1)), // Light cream color
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 300.ms).scaleXY(begin: 0.95);
                },
              ),
              
              const SizedBox(height: 24),
              
              // --- Stats Grid ---
              Consumer2<SalesProvider, InventoryProvider>(
                builder: (context, sales, inventory, child) {
                  // Today's Orders
                  final todayOrders = sales.orders.where((o) => 
                    o.deliveryDate.year == now.year && o.deliveryDate.month == now.month && o.deliveryDate.day == now.day
                  ).toList();
                  final inProgressToday = todayOrders.where((o) => o.orderStatus != 'Delivered' && o.orderStatus != 'Cancelled').length;

                  // Pending Orders
                  final pendingDeliveries = sales.orders.where((o) => o.orderStatus != 'Delivered' && o.orderStatus != 'Cancelled').length;
                  final nextDeliveryText = _getNextDeliveryTime(sales.orders);

                  // Profit Margin
                  double totalRev = sales.orders.fold(0.0, (s, o) => s + o.amount);
                  double totalProfit = sales.orders.fold(0.0, (s, o) => s + o.profitGenerated);
                  int margin = totalRev > 0 ? ((totalProfit / totalRev) * 100).round() : 0;

                  // Inventory Level
                  int totalItems = inventory.ingredients.length;
                  int overallStockPercent = 100;
                  String lowItemStr = 'All stock good';
                  if (totalItems > 0) {
                    double totalFill = 0;
                    double minFill = 1.0;
                    for (var item in inventory.ingredients) {
                      double fill = item.totalStockAdded > 0 ? item.quantityAvailable / item.totalStockAdded : 0;
                      totalFill += fill;
                      if (fill < minFill) {
                        minFill = fill;
                        lowItemStr = '${item.name} low (${item.quantityAvailable.toInt()}${item.unit})';
                      }
                    }
                    overallStockPercent = ((totalFill / totalItems) * 100).round();
                  }

                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                    children: [
                      _buildGridStatCard(
                        context,
                        title: "Today's Orders",
                        value: todayOrders.length.toString(),
                        subtitle: '$inProgressToday in progress',
                        icon: Icons.bakery_dining_rounded,
                      ),
                      _buildGridStatCard(
                        context,
                        title: "Pending Orders",
                        value: pendingDeliveries.toString(),
                        subtitle: nextDeliveryText,
                        icon: Icons.pending_actions_rounded,
                      ),
                      _buildGridStatCard(
                        context,
                        title: "Profit Summary",
                        value: '$margin%',
                        subtitle: 'Margin maintained',
                        icon: Icons.receipt_long_rounded,
                      ),
                      _buildGridStatCard(
                        context,
                        title: "Inventory Level",
                        value: '$overallStockPercent%',
                        subtitle: lowItemStr,
                        subtitleColor: overallStockPercent < 30 ? AppColors.errorRed : AppColors.textMutedDark,
                        icon: Icons.hourglass_bottom_rounded,
                      ),
                    ],
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1);
                },
              ),

              const SizedBox(height: 32),

              // --- Upcoming Orders ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Upcoming Orders', style: Theme.of(context).textTheme.headlineMedium),
                  TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SalesScreen()));
                    },
                    child: const Text('See Schedule', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryAccent)),
                  ),
                ],
              ).animate().fadeIn(delay: 500.ms),
              const SizedBox(height: 16),

              Consumer<SalesProvider>(
                builder: (context, sales, child) {
                  final upcoming = sales.orders.where((o) => 
                    o.orderStatus != 'Delivered' && o.orderStatus != 'Cancelled'
                  ).toList();
                  upcoming.sort((a, b) => a.deliveryDate.compareTo(b.deliveryDate));
                  
                  if (upcoming.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.primaryAccent.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(child: Text('No upcoming orders scheduled.')),
                    ).animate().fadeIn(delay: 600.ms);
                  }

                  return SizedBox(
                    height: 210,
                    child: ListView.builder(
                      clipBehavior: Clip.none,
                      scrollDirection: Axis.horizontal,
                      itemCount: upcoming.length,
                      itemBuilder: (context, index) {
                        final order = upcoming[index];
                        String driverStr;
                        if (order.pickupType == 'Self Pick') {
                          driverStr = 'Self Pick-up';
                        } else {
                          driverStr = (order.deliveryPersonName != null && order.deliveryPersonName!.isNotEmpty) 
                              ? '${order.deliveryPersonName} • Assigned' 
                              : 'Unassigned';
                        }
                            
                        return Container(
                          width: 280,
                          margin: const EdgeInsets.only(right: 16, top: 12, bottom: 20),
                          padding: const EdgeInsets.all(20),
                          decoration: AppTheme.glassDecoration(context).copyWith(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryAccent.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.fastfood_rounded, size: 20, color: AppColors.primaryAccent),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryAccent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      DateFormat('dd MMM, hh:mm a').format(order.deliveryDate),
                                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(order.customerName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text('${order.quantity.toInt()}x ${order.productName}', style: Theme.of(context).textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                              const Spacer(),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: AppColors.primaryAccent.withValues(alpha: 0.2),
                                    child: Text(
                                      driverStr[0].toUpperCase(), 
                                      style: const TextStyle(fontSize: 10, color: AppColors.primaryAccent, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(driverStr, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1);
                },
              ),

              const SizedBox(height: 40),

              // --- Recent Activities ---
              Text('Recent Activities', style: Theme.of(context).textTheme.headlineMedium)
                  .animate().fadeIn(delay: 700.ms),
              const SizedBox(height: 16),
              
              Consumer<ActivityProvider>(
                builder: (context, activityProvider, child) {
                  if (activityProvider.activities.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(24),
                      decoration: AppTheme.glassDecoration(context),
                      child: const Center(child: Text('No recent activities.')),
                    ).animate().fadeIn(delay: 800.ms);
                  }
                  
                  return Container(
                    decoration: AppTheme.glassDecoration(context),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: List.generate(
                        activityProvider.activities.length > 5 ? 5 : activityProvider.activities.length, 
                        (index) {
                          final activity = activityProvider.activities[index];
                          final isLast = index == (activityProvider.activities.length > 5 ? 4 : activityProvider.activities.length - 1);
                          return _buildTimelineItem(context, activity, isLast);
                        }
                      ),
                    ),
                  ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1);
                },
              ),
            ]),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
      ],
    );
  }

  Widget _buildGridStatCard(BuildContext context, {
    required String title, 
    required String value, 
    required String subtitle, 
    required IconData icon,
    Color? subtitleColor,
  }) {
    return Container(
      decoration: AppTheme.glassDecoration(context).copyWith(
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurface),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title, 
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 32, fontWeight: FontWeight.bold, height: 1.0)),
          const SizedBox(height: 8),
          Text(subtitle, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 12, color: subtitleColor ?? AppColors.textMutedDark)),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(BuildContext context, AppActivity activity, bool isLast) {
    IconData icon;
    Color iconBgColor;
    Color iconColor;

    switch (activity.type) {
      case 'order_placed':
        icon = Icons.shopping_cart_outlined;
        iconBgColor = Colors.red.shade50;
        iconColor = Colors.red.shade400;
        break;
      case 'payment_confirmed':
        icon = Icons.payments_outlined;
        iconBgColor = Colors.orange.shade50;
        iconColor = Colors.orange.shade400;
        break;
      case 'status_changed':
        icon = Icons.check_circle_outline;
        iconBgColor = Colors.green.shade50;
        iconColor = Colors.green.shade600;
        break;
      default:
        icon = Icons.info_outline;
        iconBgColor = Colors.grey.shade100;
        iconColor = Colors.grey.shade600;
    }

    String timeStr;
    final diff = DateTime.now().difference(activity.timestamp);
    if (diff.inMinutes < 60) {
      timeStr = '${diff.inMinutes} mins ago';
    } else if (diff.inHours < 24) {
      timeStr = '${diff.inHours} hours ago';
    } else {
      timeStr = 'Yesterday at ${DateFormat('h:mm a').format(activity.timestamp)}';
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: iconBgColor,
                  child: Icon(icon, size: 16, color: iconColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.primaryAccent.withValues(alpha: 0.2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('$timeStr • ${activity.description}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
