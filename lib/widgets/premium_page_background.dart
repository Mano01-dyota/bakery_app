import 'dart:math';
import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme.dart';
import '../providers/sales_provider.dart';
import '../providers/settings_provider.dart';
import '../screens/settings_screen.dart';
import 'package:provider/provider.dart';

class PremiumPageBackground extends StatelessWidget {
  final List<Widget> slivers;
  final String heroImage;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final List<IconData> floatingIcons;
  final Widget? floatingActionButton;

  const PremiumPageBackground({
    super.key,
    required this.slivers,
    required this.heroImage,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.floatingIcons,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final random = Random(42); // Fixed seed for stable layout

    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          // Global AppBackground handles the image and overlay!


          // 2. Floating Animated Icons
          if (floatingIcons.isNotEmpty)
            ...List.generate(12, (index) {
              final icon = floatingIcons[index % floatingIcons.length];
              final xPos = random.nextDouble() * size.width;
              final yPos = random.nextDouble() * size.height;
              final iconSize = 40.0 + random.nextDouble() * 60.0;
              final delay = random.nextInt(2000);
              final duration = 4000 + random.nextInt(2000);
              final yOffset = 15.0 + random.nextDouble() * 15.0;

              return Positioned(
                left: xPos,
                top: yPos,
                child: Icon(
                  icon,
                  size: iconSize,
                  color: Colors.white.withValues(alpha: 0.05),
                )
                    .animate(onPlay: (controller) => controller.repeat(reverse: true))
                    .moveY(
                      begin: -yOffset,
                      end: yOffset,
                      duration: duration.ms,
                      curve: Curves.easeInOutSine,
                      delay: delay.ms,
                    ),
              );
            }),

          // 3. Foreground Scroll Content
          Positioned.fill(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Premium Hero Section
                SliverAppBar(
                  expandedHeight: 160.0,
                  pinned: true,
                  stretch: true,
                  backgroundColor: Colors.transparent,

                  actions: [
                    Consumer<SalesProvider>(
                      builder: (context, sales, child) {
                        final today = DateTime.now();
                        final pendingToday = sales.orders.where((o) {
                          return o.deliveryDate.year == today.year && 
                                 o.deliveryDate.month == today.month && 
                                 o.deliveryDate.day == today.day && 
                                 o.orderStatus != 'Delivered';
                        }).length;
                        
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications_outlined),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) {
                                    return Consumer<SalesProvider>(
                                      builder: (context, modalSales, child) {
                                        final todayOrders = modalSales.orders.where((o) {
                                          return o.deliveryDate.year == today.year && 
                                                 o.deliveryDate.month == today.month && 
                                                 o.deliveryDate.day == today.day && 
                                                 o.orderStatus != 'Delivered';
                                        }).toList();

                                        return Container(
                                          decoration: AppTheme.glassDecoration(context).copyWith(
                                            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                          ),
                                          padding: const EdgeInsets.all(24),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Notifications', style: Theme.of(context).textTheme.headlineMedium),
                                              const SizedBox(height: 16),
                                              if (todayOrders.isEmpty)
                                                Padding(
                                                  padding: const EdgeInsets.all(16.0),
                                                  child: Center(
                                                    child: Text(
                                                      'There are no notifications.',
                                                      style: Theme.of(context).textTheme.bodyLarge,
                                                    ),
                                                  ),
                                                )
                                              else
                                                Flexible(
                                                  child: ListView.builder(
                                                    shrinkWrap: true,
                                                    itemCount: todayOrders.length,
                                                    itemBuilder: (context, index) {
                                                      final order = todayOrders[index];
                                                      return Container(
                                                        margin: const EdgeInsets.only(bottom: 8),
                                                        decoration: BoxDecoration(
                                                          color: Theme.of(context).brightness == Brightness.dark 
                                                              ? Colors.white.withValues(alpha: 0.05) 
                                                              : Colors.black.withValues(alpha: 0.05),
                                                          borderRadius: BorderRadius.circular(12),
                                                        ),
                                                        child: ListTile(
                                                          leading: CircleAvatar(
                                                            backgroundColor: AppColors.primaryAccent.withValues(alpha: 0.1),
                                                            child: const Icon(Icons.receipt_long, color: AppColors.primaryAccent),
                                                          ),
                                                          title: Text('Order: ${order.customerName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                                          subtitle: Text('${order.quantity}x ${order.productName}'),
                                                          trailing: const Text('Pending', style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold)),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              const SizedBox(height: 16),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                            if (pendingToday > 0)
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$pendingToday',
                                    style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () {
                         Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                      },
                    ),
                    const SizedBox(width: 8),
                    Consumer<SettingsProvider>(
                      builder: (context, settingsProvider, child) {
                        final logoBase64 = settingsProvider.settings.logoBase64;
                        if (logoBase64.isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 16.0, top: 4.0, bottom: 4.0),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.primaryAccent.withValues(alpha: 0.5), width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                              child: ClipOval(
                                child: Image.memory(
                                  base64Decode(logoBase64),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.store, size: 24),
                                ),
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [
                      StretchMode.zoomBackground,
                      StretchMode.blurBackground,
                    ],
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: AppGradients.glassGradient,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(40),
                        ),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Smooth transition to content
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Theme.of(context).brightness == Brightness.dark ? Colors.black.withValues(alpha: 0.0) : Colors.white.withValues(alpha: 0.0),
                                    Theme.of(context).brightness == Brightness.dark ? Colors.black.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.3),
                                    Theme.of(context).brightness == Brightness.dark ? Colors.black.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.6),
                                  ],
                                  stops: const [0.0, 0.7, 1.0],
                                ),
                              ),
                            ),
                          ),
                          // Text Content
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 60, bottom: 20, left: 24, right: 24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$title\n$subtitle',
                                    style: (Theme.of(context).textTheme.headlineLarge!).copyWith(
                                      height: 1.1,
                                    ),
                                  ).animate().fadeIn().slideX(begin: -0.1),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Content Slivers
                ...slivers,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
