import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';

class GenerationCardTabs extends StatelessWidget {
  final int totalCards;
  final int currentCardIndex;
  final List<bool> isLoading;
  final List<String> errorMessages;
  final List<List<String>> generatedImageUrls;
  final ValueChanged<int> onTabTap;

  const GenerationCardTabs({
    super.key,
    required this.totalCards,
    required this.currentCardIndex,
    required this.isLoading,
    required this.errorMessages,
    required this.generatedImageUrls,
    required this.onTabTap,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.getScaledPadding(context, 20.0);
    final verticalPadding = Responsive.getScaledPadding(context, 12.0);
    final tabSize = Responsive.getScaledSize(context, 48.0);
    final tabMargin = Responsive.getScaledPadding(context, 6.0);
    final iconSize = Responsive.getScaledSize(context, 18.0);
    final fontSize = Responsive.getScaledFontSize(context, 18.0);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalCards, (index) {
          final isSelected = index == currentCardIndex;
          final isLoading = this.isLoading[index];
          final hasError = errorMessages[index].isNotEmpty;
          final isComplete =
              !isLoading && generatedImageUrls[index].isNotEmpty;

          return GestureDetector(
            onTap: () => onTabTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.symmetric(horizontal: tabMargin),
              width: tabSize,
              height: tabSize,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.2)
                    : Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(
                  color: hasError
                      ? Colors.red.withOpacity(isSelected ? 0.6 : 0.3)
                      : isComplete
                      ? Colors.green.withOpacity(isSelected ? 0.6 : 0.3)
                      : isSelected
                      ? Colors.white.withOpacity(0.4)
                      : Colors.white.withOpacity(0.1),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Center(
                child: isLoading
                    ? SizedBox(
                        width: Responsive.getScaledSize(context, 20),
                        height: Responsive.getScaledSize(context, 20),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white.withOpacity(0.8),
                          ),
                        ),
                      )
                    : hasError
                    ? Icon(
                        Icons.error_outline,
                        size: iconSize,
                        color: Colors.red.withOpacity(0.8),
                      )
                    : isComplete
                    ? Icon(
                        Icons.check_circle,
                        size: iconSize,
                        color: Colors.green.withOpacity(0.8),
                      )
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

