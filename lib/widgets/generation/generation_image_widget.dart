import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class GenerationImageWidget extends StatelessWidget {
  final String imageUrl;

  const GenerationImageWidget({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.startsWith('data:')) {
      try {
        final base64String = imageUrl.split(',')[1];
        final imageBytes = base64Decode(base64String);
        return Image.memory(
          Uint8List.fromList(imageBytes),
          key: ValueKey('memory_$imageUrl'),
          fit: BoxFit.cover,
          cacheWidth: 800,
          cacheHeight: 800,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppTheme.surfaceColor,
              child: Center(
                child: Icon(
                  Icons.broken_image,
                  size: 120,
                  color: AppTheme.textSecondary,
                ),
              ),
            );
          },
        );
      } catch (e) {
        return Container(
          color: AppTheme.surfaceColor,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 120,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to decode image',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                ),
              ],
            ),
          ),
        );
      }
    } else {
      return Image.network(
        imageUrl,
        key: ValueKey('network_$imageUrl'),
        fit: BoxFit.cover,
        cacheWidth: 800,
        cacheHeight: 800,
        gaplessPlayback: true,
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
            child: Center(
              child: Icon(
                Icons.broken_image,
                size: 120,
                color: AppTheme.textSecondary,
              ),
            ),
          );
        },
      );
    }
  }
}

