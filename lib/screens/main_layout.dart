import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import '../core/theme.dart';
import 'dashboard_screen.dart';
import 'inventory_screen.dart';
import 'recipe_screen.dart';
import 'sales_screen.dart';
import 'analytics_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({Key? key}) : super(key: key);

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const InventoryScreen(),
    const RecipeScreen(),
    const SalesScreen(),
    const AnalyticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Crucial for floating nav bar
      body: AnimatedSwitcher(
        duration: AppAnimations.normal,
        switchInCurve: AppAnimations.defaultCurve,
        switchOutCurve: AppAnimations.defaultCurve,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(animation),
              child: child,
            ),
          );
        },
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.md),
          height: 76,
          decoration: AppTheme.glassDecoration(context, radius: 35),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, Icons.dashboard_rounded, 'Home'),
                    _buildNavItem(1, Icons.inventory_2_rounded, 'Stock'),
                    _buildNavItem(2, Icons.receipt_long_rounded, 'Recipes'),
                    _buildNavItem(3, Icons.point_of_sale_rounded, 'Sales'),
                    _buildNavItem(4, Icons.insights_rounded, 'Analytics'),
                  ],
                ),
              ),
            ),
          ),
        ).animate().fadeIn(duration: 800.ms).slideY(begin: 1, curve: AppAnimations.defaultCurve),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppAnimations.quick,
        curve: AppAnimations.defaultCurve,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAccent.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.1 : 1.0,
              duration: AppAnimations.quick,
              child: Icon(
                icon,
                color: isSelected ? AppColors.primaryAccent : AppColors.textMutedDark,
                size: AppIcons.nav,
              ),
            ),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  label,
                  style: (Theme.of(context).textTheme.labelSmall!).copyWith(
                    color: AppColors.primaryAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.5),
              ),
          ],
        ),
      ),
    );
  }
}
