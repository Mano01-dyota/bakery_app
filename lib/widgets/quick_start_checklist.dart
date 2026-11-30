import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/theme.dart';
import '../providers/settings_provider.dart';

class QuickStartChecklist extends StatelessWidget {
  const QuickStartChecklist({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, provider, child) {
        final settings = provider.settings;
        
        final checks = [
          {'title': 'Add your first ingredient', 'done': settings.hasAddedFirstIngredient},
          {'title': 'Create your first recipe', 'done': settings.hasCreatedFirstRecipe},
          {'title': 'Calculate product cost', 'done': settings.hasCalculatedCost},
          {'title': 'Create your first order', 'done': settings.hasCreatedFirstOrder},
          {'title': 'Export your first PDF', 'done': settings.hasExportedPDF},
        ];

        final completedCount = checks.where((c) => c['done'] == true).length;
        final isComplete = completedCount == checks.length;

        if (isComplete) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.premiumLight,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Quick Start Guide',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$completedCount/${checks.length}',
                      style: const TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: completedCount / checks.length,
                backgroundColor: Colors.grey[200],
                color: AppColors.primaryAccent,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ).animate().scaleX(alignment: Alignment.centerLeft, duration: 600.ms, curve: Curves.easeOut),
              const SizedBox(height: 16),
              ...checks.map((check) {
                final isDone = check['done'] as bool;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    children: [
                      Icon(
                        isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: isDone ? AppColors.successGreen : Colors.grey[400],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        check['title'] as String,
                        style: TextStyle(
                          fontSize: 15,
                          color: isDone ? AppColors.textMutedDark : AppColors.textDark,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ],
                  ),
                ).animate().fade(duration: 400.ms);
              }),
            ],
          ),
        ).animate().slideY(begin: 0.1, duration: 400.ms).fade();
      },
    );
  }
}
