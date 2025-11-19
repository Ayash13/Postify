import 'package:flutter/material.dart';
import '../../features/home/card_data.dart';
import 'photo_card.dart';

class CardPageView extends StatelessWidget {
  final PageController pageController;
  final List<CardData> cards;
  final int currentIndex;
  final Function(int) onPageChanged;
  final Function(int) onPickImage;
  final Function(int) onRemoveImage;

  const CardPageView({
    super.key,
    required this.pageController,
    required this.cards,
    required this.currentIndex,
    required this.onPageChanged,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: pageController,
      itemCount: cards.length,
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

            if (pageController.position.haveDimensions) {
              final page = pageController.page ?? index.toDouble();
              value = (page - index).toDouble();
              final distance = value.abs();
              value = (1 - (distance * 0.4)).clamp(0.0, 1.0);

              final isLeft = index < currentIndex;
              final isRight = index > currentIndex;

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
                    child: PhotoCard(
                      card: cards[index],
                      index: index,
                      onPickImage: () => onPickImage(index),
                      onRemoveImage: () => onRemoveImage(index),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
