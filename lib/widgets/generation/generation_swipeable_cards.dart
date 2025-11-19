import 'package:flutter/material.dart';
import '../../core/utils/responsive.dart';
import 'generation_card.dart';
import 'generation_swipe_button.dart';

class GenerationSwipeableCards extends StatelessWidget {
  final List<String> imageUrls;
  final int currentVariationIndex;
  final PageController pageController;
  final ValueNotifier<bool> isSwipingNotifier;
  final ValueNotifier<double> swipeOffsetYNotifier;
  final bool isSaving;
  final List<String> selectedScenes;
  final String customPrompt;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<DragUpdateDetails> onPanUpdate;
  final ValueChanged<DragEndDetails> onPanEnd;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const GenerationSwipeableCards({
    super.key,
    required this.imageUrls,
    required this.currentVariationIndex,
    required this.pageController,
    required this.isSwipingNotifier,
    required this.swipeOffsetYNotifier,
    required this.isSaving,
    required this.selectedScenes,
    required this.customPrompt,
    required this.onPageChanged,
    required this.onPanUpdate,
    required this.onPanEnd,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrls.isEmpty) {
      return Center(
        child: Text(
          'No images generated',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: Responsive.getScaledFontSize(context, 14),
          ),
        ),
      );
    }

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: Responsive.getScaledPadding(context, 20),
            bottom: Responsive.getScaledPadding(context, 120),
          ),
          child: PageView.builder(
            key: ValueKey(
              'pageview_${imageUrls.length}_${imageUrls.isNotEmpty ? imageUrls.first.hashCode : 0}',
            ),
            controller: pageController,
            itemCount: imageUrls.length,
            physics: const ClampingScrollPhysics(),
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: pageController,
                builder: (context, child) {
                  double value = 1.0;
                  double offsetX = 0.0;
                  double offsetY = 0.0;
                  double rotation = 0.0;
                  double scale = 1.0;
                  double opacity = 1.0;

                  if (pageController.hasClients &&
                      pageController.position.haveDimensions) {
                    final page = pageController.page ?? index.toDouble();
                    value = (page - index).toDouble();
                    final distance = value.abs();
                    value = (1 - (distance * 0.1)).clamp(0.0, 1.0);

                    final isLeft = index < currentVariationIndex;
                    final isRight = index > currentVariationIndex;

                    if (isLeft) {
                      offsetX = -35.0 * (1 - value);
                      offsetY = 25.0 * (1 - value);
                      rotation = -10.0 * (1 - value) * (3.14159 / 180);
                      scale = 0.8 + (0.2 * value);
                      opacity = 0.5 + (0.5 * value);
                    } else if (isRight) {
                      offsetX = 35.0 * (1 - value);
                      offsetY = 25.0 * (1 - value);
                      rotation = 10.0 * (1 - value) * (3.14159 / 180);
                      scale = 0.8 + (0.2 * value);
                      opacity = 0.5 + (0.5 * value);
                    } else {
                      offsetX = 0.0;
                      offsetY = 0.0;
                      rotation = 0.0;
                      scale = 1.0;
                      opacity = 1.0;
                    }
                  }

                  return Transform.translate(
                    offset: Offset(offsetX, offsetY),
                    child: Transform.rotate(
                      angle: rotation,
                      child: Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity,
                          child: GenerationCard(
                            imageUrl: imageUrls[index],
                            index: index,
                            currentVariationIndex: currentVariationIndex,
                            totalVariations: imageUrls.length,
                            isSwipingNotifier: isSwipingNotifier,
                            swipeOffsetYNotifier: swipeOffsetYNotifier,
                            selectedScenes: selectedScenes,
                            customPrompt: customPrompt,
                            onPanUpdate: index == currentVariationIndex
                                ? onPanUpdate
                                : null,
                            onPanEnd: index == currentVariationIndex
                                ? onPanEnd
                                : null,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Positioned(
          bottom: Responsive.getScaledPadding(context, 10),
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GenerationSwipeButton(
                icon: Icons.close,
                label: 'Reject',
                onTap: onReject,
                isReject: true,
              ),
              SizedBox(width: Responsive.getScaledPadding(context, 20)),
              GenerationSwipeButton(
                icon: Icons.check,
                label: 'Accept',
                onTap: isSaving ? () {} : onAccept,
                isReject: false,
                isLoading: isSaving,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
