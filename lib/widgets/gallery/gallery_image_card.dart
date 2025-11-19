import 'package:flutter/material.dart';
import '../../models/image_data.dart';
import '../../core/theme/app_theme.dart';
import '../../features/profile/image_viewer_screen.dart';

class GalleryImageCard extends StatelessWidget {
  final ImageData imageData;
  final VoidCallback onDelete;

  const GalleryImageCard({
    super.key,
    required this.imageData,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ImageViewerScreen.show(
          imageUrl: imageData.imageUrl,
          scenes: imageData.scenes,
          customPrompt: imageData.customPrompt,
        );
      },
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(),
                  _buildGradientOverlay(),
                  _buildImageInfo(),
                ],
              ),
            ),
          ),
          _buildDeleteButton(),
        ],
      ),
    );
  }

  Widget _buildImage() {
    return Image.network(
      imageData.imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: AppTheme.surfaceColor,
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.textPrimary),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: AppTheme.surfaceColor,
          child: Icon(
            Icons.broken_image,
            color: AppTheme.textSecondary,
            size: 40,
          ),
        );
      },
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.4, 0.7, 1.0],
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.3),
            Colors.black.withOpacity(0.85),
          ],
        ),
      ),
    );
  }

  Widget _buildImageInfo() {
    if (imageData.isOriginal) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageData.scenes.isNotEmpty) _buildScenes(),
            if (imageData.scenes.isNotEmpty &&
                imageData.customPrompt.isNotEmpty)
              const SizedBox(height: 6),
            if (imageData.customPrompt.isNotEmpty) _buildCustomPrompt(),
          ],
        ),
      ),
    );
  }

  Widget _buildScenes() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: imageData.scenes.map((scene) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Text(
            scene,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCustomPrompt() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.edit_note, size: 14, color: Colors.white.withOpacity(0.8)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              imageData.customPrompt,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 11,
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

  Widget _buildDeleteButton() {
    return Positioned(
      top: 8,
      right: 8,
      child: GestureDetector(
        onTap: onDelete,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Icon(Icons.close, color: Colors.red, size: 20),
        ),
      ),
    );
  }
}
