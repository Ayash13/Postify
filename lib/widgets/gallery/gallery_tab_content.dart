import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/image_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../common/empty_state.dart';
import 'gallery_image_card.dart';

class GalleryTabContent extends StatelessWidget {
  final User user;
  final bool isOriginal;
  final Function(ImageData) onDelete;

  const GalleryTabContent({
    super.key,
    required this.user,
    required this.isOriginal,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('images')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.textPrimary),
            ),
          );
        }

        if (snapshot.hasError) {
          return RefreshIndicator(
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 500));
            },
            color: AppTheme.textPrimary,
            backgroundColor: AppTheme.surfaceColor,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: Center(
                  child: Text(
                    'Error loading images: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
          );
        }

        final images = snapshot.hasData && snapshot.data!.docs.isNotEmpty
            ? _parseImages(snapshot.data!.docs)
            : <ImageData>[];

        final padding = Responsive.getScaledPadding(context, 20.0);
        final spacing = Responsive.getScaledPadding(context, 12.0);

        return RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: AppTheme.textPrimary,
          backgroundColor: AppTheme.surfaceColor,
          child: images.isEmpty
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: EmptyState(
                      message: isOriginal
                          ? 'No original images yet'
                          : 'No generated images yet',
                      subtitle: 'Generate your first AI-powered photo',
                    ),
                  ),
                )
              : Padding(
                  padding: EdgeInsets.all(padding),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: images.length,
                    itemBuilder: (context, index) {
                      final imageData = images[index];
                      return GalleryImageCard(
                        imageData: imageData,
                        onDelete: () => onDelete(imageData),
                      );
                    },
                  ),
                ),
        );
      },
    );
  }

  List<ImageData> _parseImages(List<QueryDocumentSnapshot> docs) {
    final images = <ImageData>[];

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;

      if (isOriginal) {
        final originalUrl = data['originalImageUrl']?.toString();
        if (originalUrl != null && originalUrl.isNotEmpty) {
          images.add(_createImageData(doc, originalUrl, true));
        }
      } else {
        final generatedUrls =
            data['generatedImageUrls'] as List<dynamic>? ?? [];
        for (var url in generatedUrls) {
          images.add(_createImageData(doc, url.toString(), false));
        }
      }
    }

    return images;
  }

  ImageData _createImageData(
    QueryDocumentSnapshot doc,
    String imageUrl,
    bool isOriginal,
  ) {
    final data = doc.data() as Map<String, dynamic>;
    return ImageData(
      imageUrl: imageUrl,
      batchId: doc.id,
      isOriginal: isOriginal,
      scenes:
          (data['scenes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      customPrompt: data['customPrompt']?.toString() ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
