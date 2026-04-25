// breathing_background.dart
// Custom painter for the "breathing" background effect

import 'package:flutter/material.dart';
import 'dart:math' as math;

class BreathingBackground extends StatefulWidget {
  final Widget child;
  final bool isDarkMode;

  const BreathingBackground({
    Key? key,
    required this.child,
    this.isDarkMode = false,
  }) : super(key: key);

  @override
  State<BreathingBackground> createState() => _BreathingBackgroundState();
}

class _BreathingBackgroundState extends State<BreathingBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    // 9-second breathing cycle (4.5 seconds in, 4.5 seconds out)
    _controller = AnimationController(
      duration: const Duration(seconds: 9),
      vsync: this,
    )..repeat(reverse: true);

    // Smooth easing for meditative feel
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutSine,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: _BreathingPainter(
            progress: _animation.value,
            isDarkMode: widget.isDarkMode,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _BreathingPainter extends CustomPainter {
  final double progress;
  final bool isDarkMode;

  _BreathingPainter({
    required this.progress,
    required this.isDarkMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Light/Parchment theme colors
    final lightBase = const Color(0xFFFAF7F2); // Warm parchment
    final lightAccent = const Color(0xFFF5EBE0); // Slightly darker parchment
    
    // Midnight/Obsidian dark mode colors
    final darkBase = const Color(0xFF0D1117); // Deep midnight
    final darkAccent = const Color(0xFF1A1F2E); // Subtle obsidian

    final baseColor = isDarkMode ? darkBase : lightBase;
    final accentColor = isDarkMode ? darkAccent : lightAccent;

    // Interpolate between base and accent based on breathing progress
    final currentColor = Color.lerp(baseColor, accentColor, progress)!;

    // Fill the entire canvas
    final paint = Paint()
      ..color = currentColor
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      paint,
    );

    // Add a subtle radial gradient overlay for depth
    final gradientPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          currentColor.withOpacity(0.0),
          currentColor.withOpacity(0.1 * progress),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      gradientPaint,
    );
  }

  @override
  bool shouldRepaint(_BreathingPainter oldDelegate) {
    return oldDelegate.progress != progress || 
           oldDelegate.isDarkMode != isDarkMode;
  }
}
