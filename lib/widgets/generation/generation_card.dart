import 'package:flutter/material.dart';
import '../../core/utils/responsive.dart';
import 'generation_image_widget.dart';

class GenerationCard extends StatelessWidget {
  final String imageUrl;
  final int index;
  final int currentVariationIndex;
  final int totalVariations;
  final bool isSwiping;
  final double swipeOffsetY;
  final ValueChanged<DragUpdateDetails>? onPanUpdate;
  final ValueChanged<DragEndDetails>? onPanEnd;

  const GenerationCard({
    super.key,
    required this.imageUrl,
    required this.index,
    required this.currentVariationIndex,
    required this.totalVariations,
    required this.isSwiping,
    required this.swipeOffsetY,
    this.onPanUpdate,
    this.onPanEnd,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrentCard = index == currentVariationIndex;
    final swipeRotation = isSwiping && isCurrentCard
        ? (swipeOffsetY / MediaQuery.of(context).size.height) * 0.2
        : 0.0;
    final swipeOpacity = isSwiping && isCurrentCard
        ? 1.0 - (swipeOffsetY.abs() / MediaQuery.of(context).size.height) * 0.5
        : 1.0;

    return RepaintBoundary(
      child: GestureDetector(
        onPanUpdate: isCurrentCard ? onPanUpdate : null,
        onPanEnd: isCurrentCard ? onPanEnd : null,
        child: Transform.translate(
          offset: isCurrentCard ? Offset(0, swipeOffsetY) : Offset.zero,
          child: Transform.rotate(
            angle: swipeRotation,
            child: Opacity(
              opacity: swipeOpacity,
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final screenWidth = Responsive.screenWidth(context);
                    final screenHeight = Responsive.screenHeight(context);
                    final padding = Responsive.getScaledPadding(context, 20.0);
                    final spacing = Responsive.getScaledPadding(context, 12.0);

                    final availableWidth = screenWidth - (padding * 2);
                    final galleryCardWidth = (availableWidth - spacing) / 2;

                    final scaleFactor = screenWidth < 360 ? 1.6 : 1.7;
                    final cardWidth = galleryCardWidth * scaleFactor;
                    final cardHeight = cardWidth / 0.8;

                    final maxHeight = screenHeight * 0.75;
                    final finalCardHeight = cardHeight > maxHeight
                        ? maxHeight
                        : cardHeight;
                    final finalCardWidth = finalCardHeight * 0.8;

                    return Container(
                      width: finalCardWidth,
                      height: finalCardHeight,
                      margin: EdgeInsets.symmetric(
                        horizontal: Responsive.getScaledPadding(context, 6),
                        vertical: Responsive.getScaledPadding(context, 6),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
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
                            RepaintBoundary(
                              child: GenerationImageWidget(imageUrl: imageUrl),
                            ),
                            if (isSwiping && isCurrentCard)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: swipeOffsetY < 0
                                        ? Colors.green.withOpacity(0.3)
                                        : Colors.red.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      swipeOffsetY < 0
                                          ? Icons.check
                                          : Icons.close,
                                      size: 80,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            Positioned(
                              top: Responsive.getScaledPadding(context, 8),
                              right: Responsive.getScaledPadding(context, 8),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.getScaledPadding(
                                    context,
                                    12,
                                  ),
                                  vertical: Responsive.getScaledPadding(
                                    context,
                                    6,
                                  ),
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${index + 1} / $totalVariations',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: Responsive.getScaledFontSize(
                                      context,
                                      12,
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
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
          ),
        ),
      ),
    );
  }
}

