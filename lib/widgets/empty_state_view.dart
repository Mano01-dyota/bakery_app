import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme.dart';

class EmptyStateView extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const EmptyStateView({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
          Icon(icon, size: 80, color: AppColors.primaryAccent.withOpacity(0.5))
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 2000.ms, color: AppColors.primaryAccent.withOpacity(0.2))
              .shake(hz: 2, curve: Curves.easeInOutCubic, duration: 2000.ms),
          const SizedBox(height: 24),
          Text(title, style: Theme.of(context).textTheme.headlineMedium)
              .animate()
              .fadeIn(delay: 300.ms)
              .slideY(begin: 0.2),
          const SizedBox(height: 8),
          Text(message, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center)
              .animate()
              .fadeIn(delay: 500.ms),
        ],
      ),
      ),
    );
  }
}
