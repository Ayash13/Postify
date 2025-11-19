import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/image_data_service.dart';
import '../../models/image_data.dart';
import '../../widgets/common/frosted_snackbar.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/dialogs/delete_confirmation_dialog.dart';
import '../../widgets/gallery/gallery_header.dart';
import '../../widgets/gallery/gallery_tab_bar.dart';
import '../../widgets/gallery/gallery_tab_content.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();
  final ImageDataService _imageDataService = ImageDataService();
  late TabController _tabController;
  User? _currentUser;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _currentUser = _authService.currentUser;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return Scaffold(
        body: AppTheme.buildGridPattern(
          child: EmptyState(message: 'Please sign in to view your profile'),
        ),
      );
    }

    final topPadding = MediaQuery.of(context).padding.top;
    final headerPadding = Responsive.getScaledPadding(context, 20.0);

    return Scaffold(
      body: AppTheme.buildGridPattern(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: topPadding + headerPadding,
                left: headerPadding,
                right: headerPadding,
                bottom: headerPadding,
              ),
              child: const GalleryHeader(),
            ),
            GalleryTabBar(controller: _tabController),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  GalleryTabContent(
                    user: _currentUser!,
                    isOriginal: false,
                    onDelete: _showDeleteConfirmation,
                  ),
                  GalleryTabContent(
                    user: _currentUser!,
                    isOriginal: true,
                    onDelete: _showDeleteConfirmation,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(ImageData imageData) {
    DeleteConfirmationDialog.show(
      isDeleting: _isDeleting,
      onConfirm: () {
        Navigator.of(context).pop();
        Future.delayed(const Duration(milliseconds: 300), () {
          _deleteImage(imageData);
        });
      },
    );
  }

  Future<void> _deleteImage(ImageData imageData) async {
    if (_isDeleting || imageData.batchId == null) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await _storageService.deleteImageFromUrl(imageData.imageUrl);

      await _imageDataService.deleteImageFromBatch(
        batchId: imageData.batchId!,
        imageUrl: imageData.imageUrl,
        isOriginal: imageData.isOriginal,
      );

      if (mounted) {
        FrostedSnackbar.show(
          title: 'Success',
          message: 'Image deleted successfully',
          icon: Icons.check_circle,
          iconColor: Colors.green,
        );
      }
    } catch (e) {
      if (mounted) {
        FrostedSnackbar.show(
          title: 'Error',
          message: 'Failed to delete image: ${e.toString()}',
          icon: Icons.error_outline,
          iconColor: Colors.red,
          backgroundColor: Colors.red.withOpacity(0.15),
          duration: const Duration(seconds: 3),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }
}
