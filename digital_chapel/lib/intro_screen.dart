// intro_screen.dart
// Beautiful animated intro screen for Digital Chapel

import 'package:flutter/material.dart';
import 'dart:math' as math;

class IntroScreen extends StatefulWidget {
  final VoidCallback onComplete;
  final bool isDarkMode;

  const IntroScreen({
    Key? key,
    required this.onComplete,
    this.isDarkMode = false,
  }) : super(key: key);

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late AnimationController _breathController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _breathAnimation;

  @override
  void initState() {
    super.initState();

    // Fade in animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    // Scale animation
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeOutCubic,
    );

    // Slide up animation for subtitle
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    // Breathing glow animation
    _breathController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    _breathAnimation = CurvedAnimation(
      parent: _breathController,
      curve: Curves.easeInOutSine,
    );

    // Start animations in sequence
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _scaleController.forward();
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      _slideController.forward();
    });

    // Navigate after delay
    Future.delayed(const Duration(milliseconds: 3500), () {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor:
          widget.isDarkMode ? const Color(0xFF0D1117) : const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _breathAnimation,
            builder: (context, child) {
              return CustomPaint(
                painter: _IntroBackgroundPainter(
                  progress: _breathAnimation.value,
                  isDarkMode: widget.isDarkMode,
                ),
                size: screenSize,
              );
            },
          ),

          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated cross icon
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: AnimatedBuilder(
                      animation: _breathAnimation,
                      builder: (context, child) {
                        return Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: (widget.isDarkMode
                                        ? const Color(0xFFB8956A)
                                        : const Color(0xFF8B7355))
                                    .withOpacity(0.3 * _breathAnimation.value),
                                blurRadius: 40 * _breathAnimation.value,
                                spreadRadius: 10 * _breathAnimation.value,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.add,
                            size: 80,
                            color: widget.isDarkMode
                                ? const Color(0xFFB8956A)
                                : const Color(0xFF8B7355),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // App name
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Text(
                      'Digital Chapel',
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: 42,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: widget.isDarkMode
                            ? const Color(0xFFE8E6E3)
                            : const Color(0xFF2C2C2C),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Subtitle with slide animation
                SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Text(
                      'Worship in Spirit',
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 1.5,
                        color: widget.isDarkMode
                            ? const Color(0xFF9A8B7A)
                            : const Color(0xFF8B7355),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroBackgroundPainter extends CustomPainter {
  final double progress;
  final bool isDarkMode;

  _IntroBackgroundPainter({
    required this.progress,
    required this.isDarkMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final baseColor = isDarkMode
        ? const Color(0xFF0D1117)
        : const Color(0xFFFAF7F2);
    final accentColor = isDarkMode
        ? const Color(0xFF1A1F2E)
        : const Color(0xFFF5EBE0);

    // Background
    final bgPaint = Paint()..color = baseColor;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      bgPaint,
    );

    // Radial gradient with breathing effect
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.max(size.width, size.height);

    final gradientPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.8,
        colors: [
          accentColor.withOpacity(0.3 * progress),
          baseColor,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawCircle(center, maxRadius * 0.6, gradientPaint);
  }

  @override
  bool shouldRepaint(_IntroBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}