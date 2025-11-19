import 'package:flutter/material.dart';
import '../../core/utils/responsive.dart';
import 'generation_image_widget.dart';

class GenerationCard extends StatelessWidget {
  final String imageUrl;
  final int index;
  final int currentVariationIndex;
  final int totalVariations;
  final ValueNotifier<bool> isSwipingNotifier;
  final ValueNotifier<double> swipeOffsetYNotifier;
  final List<String> selectedScenes;
  final String customPrompt;
  final ValueChanged<DragUpdateDetails>? onPanUpdate;
  final ValueChanged<DragEndDetails>? onPanEnd;

  const GenerationCard({
    super.key,
    required this.imageUrl,
    required this.index,
    required this.currentVariationIndex,
    required this.totalVariations,
    required this.isSwipingNotifier,
    required this.swipeOffsetYNotifier,
    required this.selectedScenes,
    required this.customPrompt,
    this.onPanUpdate,
    this.onPanEnd,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrentCard = index == currentVariationIndex;
    final screenHeight = MediaQuery.of(context).size.height;
    final aspectRatio = 0.8;
    final cardHeight = screenHeight * 0.5;
    final cardWidth = cardHeight * aspectRatio;

    final cardContent = RepaintBoundary(
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: Responsive.getScaledPadding(context, 6),
          vertical: Responsive.getScaledPadding(context, 6),
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: GenerationImageWidget(imageUrl: imageUrl),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: isSwipingNotifier,
                builder: (context, isSwiping, _) {
                  return ValueListenableBuilder<double>(
                    valueListenable: swipeOffsetYNotifier,
                    builder: (context, swipeOffsetY, __) {
                      if (isSwiping && isCurrentCard) {
                        return Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: swipeOffsetY < 0
                                  ? Colors.green.withOpacity(0.3)
                                  : Colors.red.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Icon(
                                swipeOffsetY < 0 ? Icons.check : Icons.close,
                                size: 80,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  );
                },
              ),
              Positioned(
                top: Responsive.getScaledPadding(context, 8),
                right: Responsive.getScaledPadding(context, 8),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.getScaledPadding(context, 12),
                    vertical: Responsive.getScaledPadding(context, 6),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${index + 1} / $totalVariations',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.getScaledFontSize(context, 12),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return RepaintBoundary(
      child: GestureDetector(
        onPanUpdate: isCurrentCard ? onPanUpdate : null,
        onPanEnd: isCurrentCard ? onPanEnd : null,
        child: ValueListenableBuilder<double>(
          valueListenable: swipeOffsetYNotifier,
          builder: (context, swipeOffsetY, _) {
            return ValueListenableBuilder<bool>(
              valueListenable: isSwipingNotifier,
              builder: (context, isSwiping, __) {
                final swipeRotation = isSwiping && isCurrentCard
                    ? (swipeOffsetY / screenHeight) * 0.2
                    : 0.0;
                final swipeOpacity = isSwiping && isCurrentCard
                    ? 1.0 - (swipeOffsetY.abs() / screenHeight) * 0.5
                    : 1.0;

                return Transform(
                  transform: Matrix4.identity()
                    ..translate(0.0, isCurrentCard ? swipeOffsetY : 0.0)
                    ..rotateZ(swipeRotation),
                  alignment: Alignment.center,
                  child: Opacity(
                    opacity: swipeOpacity,
                    child: Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: cardWidth,
                        height: cardHeight,
                        child: cardContent,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
