import 'dart:io';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';

class AvailablePhotosDialog extends StatelessWidget {
  final Function(File, String) onImageSelected;

  const AvailablePhotosDialog({super.key, required this.onImageSelected});

  static void show({required Function(File, String) onImageSelected}) {
    Get.dialog(AvailablePhotosDialog(onImageSelected: onImageSelected));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const SizedBox.shrink();
    }

    final dialogPadding = Responsive.getScaledPadding(context, 20.0);
    final containerPadding = Responsive.getScaledPadding(context, 24.0);
    final titleFontSize = Responsive.getScaledFontSize(context, 20.0);
    final spacing = Responsive.getScaledPadding(context, 20.0);
    final bottomSpacing = Responsive.getScaledPadding(context, 16.0);
    final screenHeight = Responsive.screenHeight(context);
    final maxHeight = screenHeight * (screenHeight < 700 ? 0.75 : 0.8);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(dialogPadding),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            constraints: BoxConstraints(maxHeight: maxHeight),
            padding: EdgeInsets.all(containerPadding),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Select Photo',
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: spacing),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('images')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Container(
                          padding: const EdgeInsets.all(40),
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.textPrimary,
                            ),
                          ),
                        );
                      }

                      if (snapshot.hasError || !snapshot.hasData) {
                        return Container(
                          padding: const EdgeInsets.all(40),
                          child: const Text(
                            'Error loading photos',
                            style: TextStyle(color: Colors.red),
                          ),
                        );
                      }

                      final images = <String>[];
                      for (var doc in snapshot.data!.docs) {
                        final data = doc.data() as Map<String, dynamic>;
                        final originalUrl = data['originalImageUrl']
                            ?.toString();
                        if (originalUrl != null && originalUrl.isNotEmpty) {
                          images.add(originalUrl);
                        }
                      }

                      if (images.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 48,
                                color: Colors.white.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No photos available',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final gridSpacing = Responsive.getScaledPadding(
                        context,
                        8.0,
                      );

                      return GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: gridSpacing,
                          mainAxisSpacing: gridSpacing,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: images.length,
                        itemBuilder: (context, imgIndex) {
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () async {
                                try {
                                  final response = await http.get(
                                    Uri.parse(images[imgIndex]),
                                  );
                                  if (response.statusCode == 200) {
                                    final tempDir = Directory.systemTemp;
                                    final file = File(
                                      '${tempDir.path}/selected_${DateTime.now().millisecondsSinceEpoch}.jpg',
                                    );
                                    await file.writeAsBytes(response.bodyBytes);
                                    if (context.mounted) {
                                      onImageSelected(file, images[imgIndex]);
                                      Get.back();
                                    }
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    Get.snackbar(
                                      'Error',
                                      'Failed to load image: ${e.toString()}',
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red.withOpacity(
                                        0.9,
                                      ),
                                      colorText: Colors.white,
                                      borderRadius: 20,
                                      margin: const EdgeInsets.all(20),
                                      duration: const Duration(seconds: 3),
                                    );
                                  }
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  images[imgIndex],
                                  fit: BoxFit.cover,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                        if (loadingProgress == null)
                                          return child;
                                        return Container(
                                          color: AppTheme.surfaceColor,
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              value:
                                                  loadingProgress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? loadingProgress
                                                            .cumulativeBytesLoaded /
                                                        loadingProgress
                                                            .expectedTotalBytes!
                                                  : null,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    AppTheme.textPrimary,
                                                  ),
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
                                        size: 24,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                SizedBox(height: bottomSpacing),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: Responsive.getScaledPadding(context, 14),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Responsive.getScaledFontSize(context, 16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
