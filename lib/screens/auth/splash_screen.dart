import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../root_router.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startAnimationAndRoute();
  }

  Future<void> _startAnimationAndRoute() async {
    // Elegant intro animation timing
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    await Future.delayed(const Duration(milliseconds: 200));

    if (authProvider.isAuthenticated) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const RootRouter(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 1000),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 1000),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          // A premium radial gradient that looks like spotlighting on a dark luxury background
          gradient: RadialGradient(
            colors: [Color(0xFF38261C), Color(0xFF140D09)],
            center: Alignment.center,
            radius: 1.2,
          ),
        ),
        child: Stack(
          children: [
            // Ambient glowing orbs in the background (Luxury bokeh effect)
            ...List.generate(10, (index) {
              final random = Random(index);
              final startX = random.nextDouble() * 2 - 1;
              final startY = random.nextDouble() * 2 - 1;
              final size = random.nextDouble() * 100 + 50;
              
              return Positioned.fill(
                child: Align(
                  alignment: Alignment(startX, startY),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: AppColors.primaryAccent.withOpacity(0.03),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryAccent.withOpacity(0.05),
                          blurRadius: 40,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .scaleXY(end: 1.3, duration: (4000 + random.nextInt(2000)).ms, curve: Curves.easeInOutSine)
                  .fadeIn(duration: 2000.ms),
                ),
              );
            }),

            // Floating premium gold dust effect
            ...List.generate(25, (index) {
              final random = Random(index + 100);
              final startX = random.nextDouble() * 2 - 1;
              final size = random.nextDouble() * 4 + 2;
              
              return Positioned.fill(
                child: Align(
                  alignment: Alignment(startX, 1.2),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withOpacity(0.3), // Soft gold
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withOpacity(0.5),
                          blurRadius: 6,
                          spreadRadius: 1,
                        )
                      ]
                    ),
                  ).animate(
                    onPlay: (controller) => controller.repeat(),
                  ).moveY(
                    begin: 0,
                    end: -1000,
                    duration: (4000 + random.nextInt(4000)).ms,
                    curve: Curves.linear,
                  ).moveX(
                    begin: 0,
                    end: (random.nextDouble() - 0.5) * 100, // Slight horizontal drift
                    duration: (4000 + random.nextInt(4000)).ms,
                    curve: Curves.easeInOutSine,
                  ).fadeIn(
                    duration: 1000.ms,
                  ).fadeOut(
                    delay: 3000.ms,
                    duration: 1000.ms,
                  ),
                ),
              );
            }),

            // Main Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo with a premium floating and glowing effect
                  Hero(
                    tag: 'app_logo',
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 40,
                            spreadRadius: 10,
                            offset: const Offset(0, 20),
                          ),
                          // Subtle inner glow
                          BoxShadow(
                            color: AppColors.primaryAccent.withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: -5,
                          )
                        ],
                        borderRadius: BorderRadius.circular(44), // Slightly softer radius
                        border: Border.all(
                          color: AppColors.primaryAccent.withOpacity(0.15),
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(44),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  )
                      // Entrance
                      .animate()
                      .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), duration: 1200.ms, curve: Curves.elasticOut)
                      .fadeIn(duration: 800.ms)
                      // Continuous gentle floating heartbeat
                      .then()
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(begin: 0, end: -8, duration: 2000.ms, curve: Curves.easeInOutSine)
                      .scaleXY(end: 1.02, duration: 2000.ms, curve: Curves.easeInOutSine),

                  const SizedBox(height: 32),

                  // App Name with luxury shimmer
                  Text(
                    'BAKEFLOW', // Uppercase for premium brand feel
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w900, // Thicker, bolder font
                          color: Colors.white,
                          letterSpacing: 8.0, // High letter spacing is a luxury hallmark
                          fontSize: 42,
                        ),
                  )
                      .animate()
                      .fadeIn(delay: 600.ms, duration: 1000.ms)
                      .slideY(begin: 0.1, end: 0, duration: 1000.ms, curve: Curves.easeOut)
                      // Add a premium metallic sweep/shimmer over the text
                      .shimmer(delay: 1600.ms, duration: 1500.ms, color: AppColors.primaryAccent.withOpacity(0.5)),

                  const SizedBox(height: 16),

                  // Elegant minimal Tagline
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3), width: 1),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Premium Bakery Management',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AppColors.primaryAccent.withOpacity(0.9),
                                letterSpacing: 2.0,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage. Bake. Grow.',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white60,
                                letterSpacing: 4.0,
                                fontWeight: FontWeight.w400,
                                fontSize: 10,
                              ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 600.ms, duration: 800.ms)
                      .scaleXY(begin: 0.9, end: 1.0, duration: 800.ms, curve: Curves.easeOut),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
