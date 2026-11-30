import 'dart:ui';
import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Premium Bakery Workspace Global Background
        Positioned.fill(
          child: Image.asset(
            'assets/images/global_bg.png',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high, // Ensures ultra-crisp scaling
          ),
        ),
        
        // True Glass Blur Layer
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
            child: Container(
              color: Colors.transparent,
            ),
          ),
        ),
        
        // Adaptive Contrast Overlay
        // Elegant overlay to preserve readability while letting artwork shine
        Positioned.fill(
          child: Container(
            color: isDark 
                ? Colors.black.withValues(alpha: 0.5) 
                : Colors.white.withValues(alpha: 0.5),
          ),
        ),

        // The Application Navigation & Content Layer
        Positioned.fill(
          child: child,
        ),
      ],
    );
  }
}
