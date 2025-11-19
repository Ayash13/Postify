import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';

class GenerationErrorState extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const GenerationErrorState({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.getScaledPadding(context, 40.0);
    final iconSize = Responsive.getScaledSize(context, 80.0);
    final iconInnerSize = Responsive.getScaledSize(context, 40.0);
    final titleFontSize = Responsive.getScaledFontSize(context, 18.0);
    final messageFontSize = Responsive.getScaledFontSize(context, 14.0);
    final buttonFontSize = Responsive.getScaledFontSize(context, 14.0);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: iconSize,
                height: iconSize,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.error_outline,
                  size: iconInnerSize,
                  color: Colors.red.withOpacity(0.8),
                ),
              ),
              SizedBox(height: Responsive.getScaledPadding(context, 20)),
              Text(
                'Generation Failed',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: Responsive.getScaledPadding(context, 12)),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: messageFontSize,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: Responsive.getScaledPadding(context, 24)),
              GestureDetector(
                onTap: onRetry,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.getScaledPadding(context, 24),
                    vertical: Responsive.getScaledPadding(context, 12),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh,
                        color: Colors.white,
                        size: Responsive.getScaledSize(context, 18),
                      ),
                      SizedBox(width: Responsive.getScaledPadding(context, 8)),
                      Text(
                        'Retry',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: buttonFontSize,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
