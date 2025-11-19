import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/category_chip.dart';
import '../../features/home/card_data.dart';

class SceneSelectionList extends StatelessWidget {
  final CardData currentCard;
  final bool showAllScenes;
  final Function(String) onToggleScene;

  const SceneSelectionList({
    super.key,
    required this.currentCard,
    required this.showAllScenes,
    required this.onToggleScene,
  });

  @override
  Widget build(BuildContext context) {
    final categories = AppConstants.categoryIcons;
    final visibleCategories = showAllScenes
        ? categories
        : categories.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Select Scenes (up to 3)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: visibleCategories.map((category) {
              final categoryName = category['name'] as String;
              final isSelected = currentCard.selectedScenes.contains(
                categoryName,
              );
              return CategoryChip(
                emoji: category['icon'] as String,
                label: categoryName,
                isSelected: isSelected,
                onTap: () => onToggleScene(categoryName),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
