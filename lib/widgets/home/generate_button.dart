import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../features/home/card_data.dart';

class GenerateButton extends StatelessWidget {
  final List<CardData> cards;
  final VoidCallback onGenerate;

  const GenerateButton({
    super.key,
    required this.cards,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final readyCards = cards
        .where(
          (card) =>
              card.image != null &&
              (card.selectedScenes.isNotEmpty || card.customPrompt.isNotEmpty),
        )
        .length;
    final isEnabled = readyCards > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: isEnabled ? onGenerate : null,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: isEnabled
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Colors.white.withOpacity(0.9)],
                  )
                : null,
            color: isEnabled ? null : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isEnabled
                  ? Colors.white.withOpacity(0.3)
                  : Colors.white.withOpacity(0.1),
              width: isEnabled ? 2 : 1,
            ),
            boxShadow: isEnabled
                ? [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.auto_awesome,
                size: 22,
                color: isEnabled
                    ? AppTheme.backgroundColor
                    : Colors.white.withOpacity(0.4),
              ),
              const SizedBox(width: 12),
              Text(
                readyCards > 0
                    ? 'Generate $readyCards Photo${readyCards > 1 ? 's' : ''}'
                    : 'Add photos & scenes to generate',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isEnabled
                      ? AppTheme.backgroundColor
                      : Colors.white.withOpacity(0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
