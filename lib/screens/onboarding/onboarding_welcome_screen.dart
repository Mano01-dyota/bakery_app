import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/settings_provider.dart';
import '../main_layout.dart';
import 'onboarding_carousel_screen.dart';

class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({super.key});

  void _skipOnboarding(BuildContext context) async {
    final provider = Provider.of<SettingsProvider>(context, listen: false);
    final settings = provider.settings;
    settings.hasSeenOnboarding = true;
    await provider.updateSettings(settings);
    
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainLayout()),
      );
    }
  }

  void _startTour(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingCarouselScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  child: Hero(
                    tag: 'app_logo',
                    child: Image.asset(
                      'assets/images/app_icon.png', 
                      width: 160,
                      height: 160,
                      fit: BoxFit.contain,
                    ),
                  ).animate().fade(duration: 800.ms).scale(curve: Curves.easeOutBack),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Welcome to Your Bakery Business Hub',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                        height: 1.2,
                      ),
                    ).animate().fade(delay: 300.ms, duration: 600.ms).slideY(begin: 0.2),
                    const SizedBox(height: 16),
                    const Text(
                      'Manage inventory, recipes, pricing, orders, and profits effortlessly.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textMutedDark,
                        height: 1.5,
                      ),
                    ).animate().fade(delay: 500.ms, duration: 600.ms).slideY(begin: 0.2),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () => _startTour(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Get Started',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ).animate().fade(delay: 800.ms, duration: 500.ms).slideY(begin: 0.2),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => _skipOnboarding(context),
                      child: const Text(
                        'Skip Tour',
                        style: TextStyle(
                          color: AppColors.textMutedDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ).animate().fade(delay: 1000.ms),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
