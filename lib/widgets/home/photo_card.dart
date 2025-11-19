import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../features/home/card_data.dart';
import '../../widgets/rounded_icon_button.dart';
import '../../core/constants/app_constants.dart';

class PhotoCard extends StatelessWidget {
  final CardData card;
  final int index;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;

  const PhotoCard({
    super.key,
    required this.card,
    required this.index,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final hasScenes = card.selectedScenes.isNotEmpty;
    final hasPrompt = card.customPrompt.isNotEmpty;

    final marginH = Responsive.getScaledPadding(context, 10.0);
    final marginV = Responsive.getScaledPadding(context, 20.0);
    final contentPadding = Responsive.getScaledPadding(context, 16.0);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: marginH, vertical: marginV),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: hasScenes
              ? Colors.white.withOpacity(0.3)
              : Colors.white.withOpacity(0.1),
          width: hasScenes ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(aspectRatio: 1.0, child: _buildPhotoSection(context)),
          if (hasScenes || hasPrompt)
            Padding(
              padding: EdgeInsets.all(contentPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasScenes) _buildSceneBadges(context),
                  if (hasScenes && hasPrompt)
                    SizedBox(height: Responsive.getScaledPadding(context, 12)),
                  if (hasPrompt) _buildPrompt(context),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(32),
        topRight: Radius.circular(32),
        bottomLeft: Radius.zero,
        bottomRight: Radius.zero,
      ),
      child: card.image == null
          ? _buildEmptyPhotoSection(context)
          : _buildImageSection(context),
    );
  }

  Widget _buildEmptyPhotoSection(BuildContext context) {
    final iconSize = Responsive.getScaledSize(context, 80.0);
    final iconInnerSize = Responsive.getScaledSize(context, 40.0);
    final spacing1 = Responsive.getScaledPadding(context, 16.0);
    final spacing2 = Responsive.getScaledPadding(context, 8.0);
    final titleFontSize = Responsive.getScaledFontSize(context, 18.0);
    final subtitleFontSize = Responsive.getScaledFontSize(context, 14.0);

    return GestureDetector(
      onTap: onPickImage,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor.withOpacity(0.5),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      size: iconInnerSize,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: spacing1),
                  Text(
                    'Upload Your Photo',
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: spacing2),
                  Text(
                    'Tap to select',
                    style: TextStyle(
                      fontSize: subtitleFontSize,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildCardNumber(context),
        ],
      ),
    );
  }

  Widget _buildImageSection(BuildContext context) {
    return Stack(
      children: [
        Image.file(
          card.image!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
              ),
            ),
          ),
        ),
        _buildCardNumber(context),
        Positioned(
          top: Responsive.getScaledPadding(context, 12),
          right: Responsive.getScaledPadding(context, 12),
          child: RoundedIconButton(
            icon: Icons.close,
            onPressed: onRemoveImage,
            size: Responsive.getScaledSize(context, 40),
            backgroundColor: Colors.black.withOpacity(0.5),
            iconColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildCardNumber(BuildContext context) {
    final number = index + 1;
    final fontSize = Responsive.getScaledFontSize(context, 40.0);

    return Positioned(
      top: Responsive.getScaledPadding(context, 12),
      right: Responsive.getScaledPadding(context, 12),
      child: IgnorePointer(
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: Colors.white.withOpacity(0.1),
            height: 1.0,
            letterSpacing: -2,
          ),
        ),
      ),
    );
  }

  Widget _buildSceneBadges(BuildContext context) {
    final spacing = Responsive.getScaledPadding(context, 8.0);
    final badgePaddingH = Responsive.getScaledPadding(context, 12.0);
    final badgePaddingV = Responsive.getScaledPadding(context, 6.0);
    final iconFontSize = Responsive.getScaledFontSize(context, 14.0);
    final textSpacing = Responsive.getScaledPadding(context, 6.0);
    final textFontSize = Responsive.getScaledFontSize(context, 12.0);

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: card.selectedScenes.map((sceneName) {
        final category = AppConstants.categoryIcons.firstWhere(
          (cat) => cat['name'] == sceneName,
          orElse: () => {'icon': '✨', 'name': sceneName},
        );
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: badgePaddingH,
            vertical: badgePaddingV,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                category['icon'] as String,
                style: TextStyle(fontSize: iconFontSize),
              ),
              SizedBox(width: textSpacing),
              Text(
                sceneName,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: textFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrompt(BuildContext context) {
    final padding = Responsive.getScaledPadding(context, 12.0);
    final iconSize = Responsive.getScaledSize(context, 16.0);
    final spacing = Responsive.getScaledPadding(context, 8.0);
    final fontSize = Responsive.getScaledFontSize(context, 12.0);

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.text_fields,
            color: Colors.white.withOpacity(0.7),
            size: iconSize,
          ),
          SizedBox(width: spacing),
          Expanded(
            child: Text(
              card.customPrompt,
              style: TextStyle(
                color: Colors.white,
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
