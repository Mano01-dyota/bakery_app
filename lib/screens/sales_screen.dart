import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../providers/sales_provider.dart';
import '../providers/settings_provider.dart';
import '../core/theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/premium_page_background.dart';
import '../widgets/tour_tooltip.dart';
import 'order_form_screen.dart';
import 'orders_report_preview_screen.dart';
import '../utils/order_exporter.dart';
import '../models/order.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  String _selectedMonth = 'All';
  String _selectedQuantity = 'All';

  List<AppOrder> _getFilteredOrders(List<AppOrder> orders) {
    return orders.where((order) {
      if (_selectedMonth != 'All') {
        String orderMonth = DateFormat('MMMM').format(order.deliveryDate);
        if (orderMonth != _selectedMonth) return false;
      }
      if (_selectedQuantity != 'All') {
        if (_selectedQuantity == '0 - 10' && order.quantity > 10) return false;
        if (_selectedQuantity == '11 - 50' && (order.quantity <= 10 || order.quantity > 50)) return false;
        if (_selectedQuantity == '50+' && order.quantity <= 50) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return PremiumPageBackground(
      heroImage: AppIllustrations.sales,
      title: 'Order',
      subtitle: 'Pipeline',
      gradient: AppGradients.premiumGold,
      floatingIcons: const [Icons.shopping_bag_rounded, Icons.local_shipping_rounded, Icons.receipt_rounded, Icons.card_giftcard_rounded, Icons.cake_rounded],
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 110.0),
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.primaryAccent,
          foregroundColor: Colors.white,
          elevation: 8,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const OrderFormScreen()),
            );
          },
          icon: const Icon(Icons.add_rounded),
          label: Text('New Order', style: (Theme.of(context).textTheme.bodyLarge!).copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
        ).animate().scale(delay: 500.ms, curve: AppAnimations.defaultCurve),
      ),
      slivers: [
        Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            return SliverToBoxAdapter(
              child: TourTooltip(
                isVisible: !settingsProvider.settings.hasSeenOrdersTour,
                title: 'Order Pipeline',
                description: 'Manage your customer orders here. When you mark an order as fulfilled, ingredients are automatically deducted from your inventory.',
                onDismiss: () async {
                  final s = settingsProvider.settings;
                  s.hasSeenOrdersTour = true;
                  await settingsProvider.updateSettings(s);
                },
              ),
            );
          },
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: AppTheme.compactInputDecoration(context, 'Month'),
                    value: _selectedMonth,
                    items: ['All', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
                        .map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 14)))).toList(),
                    onChanged: (v) => setState(() => _selectedMonth = v!),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: AppTheme.compactInputDecoration(context, 'Quantity'),
                    value: _selectedQuantity,
                    items: ['All', '0 - 10', '11 - 50', '50+']
                        .map((q) => DropdownMenuItem(value: q, child: Text(q, style: const TextStyle(fontSize: 14)))).toList(),
                    onChanged: (v) => setState(() => _selectedQuantity = v!),
                  ),
                ),
                const SizedBox(width: 8),
                Consumer<SalesProvider>(
                  builder: (context, provider, child) {
                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.visibility_rounded),
                            color: AppColors.primaryAccent,
                            tooltip: 'Preview Report',
                            onPressed: () {
                              List<AppOrder> filteredList = _getFilteredOrders(provider.orders);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrdersReportPreviewScreen(orders: filteredList),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.download_rounded),
                            color: AppColors.primaryAccent,
                            tooltip: 'Download CSV',
                            onPressed: () async {
                              List<AppOrder> filteredList = _getFilteredOrders(provider.orders);
                              final settings = Provider.of<SettingsProvider>(context, listen: false).settings;
                              await OrderExporter.exportOrdersToCsv(filteredList, settings);
                            },
                          ),
                        ],
                      ),
                    );
                  }
                ),
              ],
            ),
          ),
        ),
        Consumer<SalesProvider>(
          builder: (context, provider, child) {
            List<AppOrder> filteredOrders = _getFilteredOrders(provider.orders);
            if (filteredOrders.isEmpty) {
              return SliverFillRemaining(
                child: const EmptyStateView(
                  title: 'No Orders Yet',
                  message: 'Your order pipeline is clear.',
                  icon: Icons.receipt_long_outlined,
                ).animate().fadeIn(),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final order = filteredOrders[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderFormScreen(existingOrder: order),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        decoration: AppTheme.glassDecoration(context),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(order.productName, style: (Theme.of(context).textTheme.titleLarge!)),
                              Text(currencyFormat.format(order.amount), style: (Theme.of(context).textTheme.titleLarge!).copyWith(color: AppColors.primaryAccent)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.scale_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 4),
                              Text('${order.quantity} ${order.unit}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.person, size: 16, color: AppColors.textMutedDark),
                              const SizedBox(width: 4),
                              Text(order.customerName, style: (Theme.of(context).textTheme.bodyMedium!)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: order.paymentStatus == 'Paid' ? AppColors.successGreen.withValues(alpha: 0.2) : AppColors.primaryAccent.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  order.paymentStatus, 
                                  style: (Theme.of(context).textTheme.labelSmall!).copyWith(
                                    color: order.paymentStatus == 'Paid' ? AppColors.successGreen : AppColors.primaryAccent, 
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 16, color: AppColors.textMutedDark),
                              const SizedBox(width: 4),
                              Text('Due: ${DateFormat('MMM dd, yyyy - hh:mm a').format(order.deliveryDate)}', style: (Theme.of(context).textTheme.bodyMedium!)),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _buildAnimatedStepper(context, order.orderStatus),
                        ],
                      ),
                    )).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.1, curve: AppAnimations.defaultCurve);
                  },
                  childCount: filteredOrders.length,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAnimatedStepper(BuildContext context, String currentStatus) {
    if (currentStatus == 'Cancelled') {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.errorRed.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.errorRed.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cancel_outlined, color: AppColors.errorRed),
            SizedBox(width: 8),
            Text('Order Cancelled', style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      );
    }
    
    List<String> statuses = ['Pending', 'Preparing', 'Baking', 'Decorating', 'Ready', 'Delivered'];
    int currentIndex = statuses.indexOf(currentStatus);
    if (currentIndex == -1) currentIndex = 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(statuses.length, (index) {
        bool isCompleted = index <= currentIndex;
        bool isLast = index == statuses.length - 1;
        bool isNextCompleted = index < currentIndex;
        
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index == 0 ? Colors.transparent : (isCompleted ? AppColors.primaryAccent : AppColors.textMutedDark.withValues(alpha: 0.3)),
                    ),
                  ),
                  Container(
                    height: 16,
                    width: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted ? AppColors.primaryAccent : Colors.transparent,
                      border: Border.all(
                        color: isCompleted ? AppColors.primaryAccent : AppColors.textMutedDark.withValues(alpha: 0.5),
                        width: 2,
                      ),
                      boxShadow: isCompleted ? AppShadows.premiumLight : null,
                    ),
                  ).animate(target: isCompleted ? 1 : 0).scale(),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: isLast ? Colors.transparent : (isNextCompleted ? AppColors.primaryAccent : AppColors.textMutedDark.withValues(alpha: 0.3)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                statuses[index],
                style: (Theme.of(context).textTheme.labelSmall!).copyWith(
                  fontSize: 9,
                  color: isCompleted ? AppColors.primaryAccent : AppColors.textMutedDark,
                  fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.visible,
                softWrap: false,
              ),
            ],
          ),
        );
      }),
    );
  }
}
