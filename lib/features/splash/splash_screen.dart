import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/auth_service.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _controller.forward();

    Timer(const Duration(milliseconds: 2000), () {
      _startExitAnimation();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startExitAnimation() {
    if (_isExiting) return;
    
    setState(() {
      _isExiting = true;
    });

    _controller.forward(from: 0.8).then((_) {
      _navigateToNext();
    });
  }

  void _navigateToNext() {
    final authService = AuthService();
    final user = authService.currentUser;

    if (user != null) {
      Get.offAll(
        () => const HomeScreen(),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    } else {
      Get.offAll(
        () => OnboardingScreen(
          onComplete: () {
            Get.offAll(
              () => const HomeScreen(),
              transition: Transition.fadeIn,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
            );
          },
        ),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppTheme.buildGridPattern(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              double opacity;
              double scale;

              if (_isExiting) {
                final exitProgress = (_controller.value - 0.8) / 0.2;
                opacity = 1.0 - exitProgress.clamp(0.0, 1.0);
                scale = 1.0 - (exitProgress * 0.1).clamp(0.0, 0.1);
              } else {
                final enterProgress = (_controller.value / 0.6).clamp(0.0, 1.0);
                opacity = enterProgress;
                scale = 0.8 + (enterProgress * 0.2);
              }

              return Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white,
                              const Color(0xFF808080),
                              Colors.black,
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Postify',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
