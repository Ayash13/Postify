import 'package:flutter/material.dart';
import '../../core/utils/responsive.dart';

class GenerationSwipeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isReject;
  final bool isLoading;

  const GenerationSwipeButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isReject,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonPaddingH = Responsive.getScaledPadding(context, 32.0);
    final buttonPaddingV = Responsive.getScaledPadding(context, 16.0);
    final iconSize = Responsive.getScaledSize(context, 24.0);
    final fontSize = Responsive.getScaledFontSize(context, 16.0);
    final spacing = Responsive.getScaledPadding(context, 12.0);

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Opacity(
        opacity: isLoading ? 0.6 : 1.0,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: buttonPaddingH,
            vertical: buttonPaddingV,
          ),
          decoration: BoxDecoration(
            color: isReject
                ? Colors.white.withOpacity(0.1)
                : Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isReject
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.3),
              width: isReject ? 1 : 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                SizedBox(
                  width: iconSize,
                  height: iconSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              else
                Icon(icon, color: Colors.white, size: iconSize),
              SizedBox(width: spacing),
              Text(
                isLoading ? 'Saving...' : label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

