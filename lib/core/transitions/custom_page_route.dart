import 'package:flutter/material.dart';

class OnboardingPageRoute<T> extends PageRouteBuilder<T> {
  static const _transitionDuration = Duration(milliseconds: 800);
  static const _reverseTransitionDuration = Duration(milliseconds: 600);
  static const _slideBegin = Offset(0.0, 0.08);
  static const _slideEnd = Offset.zero;
  static const _slideCurve = Curves.easeOutCubic;
  static const _scaleBegin = 0.92;
  static const _scaleEnd = 1.0;
  static const _rotationBegin = -0.02;
  static const _rotationEnd = 0.0;

  final Widget page;

  OnboardingPageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: _transitionDuration,
        reverseTransitionDuration: _reverseTransitionDuration,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = _slideBegin;
          const end = _slideEnd;
          const curve = _slideCurve;

          final slideAnimation = Tween(begin: begin, end: end).animate(
            CurvedAnimation(
              parent: animation,
              curve: const Interval(0.2, 1.0, curve: curve),
            ),
          );

          final fadeAnimation = Tween(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: animation,
              curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
            ),
          );

          final scaleAnimation = Tween(begin: _scaleBegin, end: _scaleEnd)
              .animate(
                CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0.0, 0.9, curve: Curves.easeOutCubic),
                ),
              );

          final rotationAnimation =
              Tween(begin: _rotationBegin, end: _rotationEnd).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
                ),
              );

          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: slideAnimation,
              child: AnimatedBuilder(
                animation: rotationAnimation,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: rotationAnimation.value,
                    child: ScaleTransition(scale: scaleAnimation, child: child),
                  );
                },
                child: child,
              ),
            ),
          );
        },
      );
}
