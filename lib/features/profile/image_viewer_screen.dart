import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import '../../core/utils/responsive.dart';

class ImageViewerScreen extends StatefulWidget {
  final String imageUrl;
  final List<String> scenes;
  final String customPrompt;

  const ImageViewerScreen({
    super.key,
    required this.imageUrl,
    required this.scenes,
    required this.customPrompt,
  });

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();

  static void show({
    required String imageUrl,
    required List<String> scenes,
    required String customPrompt,
  }) {
    Get.dialog(
      ImageViewerScreen(
        imageUrl: imageUrl,
        scenes: scenes,
        customPrompt: customPrompt,
      ),
      barrierColor: Colors.black.withOpacity(0.9),
    );
  }
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  bool _isSharing = false;

  Future<Uint8List> _getImageBytes() async {
    if (widget.imageUrl.startsWith('data:')) {
      final base64String = widget.imageUrl.split(',')[1];
      return Uint8List.fromList(base64Decode(base64String));
    } else {
      final response = await http.get(Uri.parse(widget.imageUrl));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw Exception('Failed to download image');
      }
    }
  }

  Future<void> _shareImage() async {
    if (_isSharing) return;

    setState(() {
      _isSharing = true;
    });

    try {
      final imageBytes = await _getImageBytes();
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${directory.path}/postify_$timestamp.jpg');
      await file.writeAsBytes(imageBytes);

      await Share.shareXFiles([XFile(file.path)], subject: 'Postify Image');
    } catch (e) {
      Get.snackbar(
        'Share failed',
        'Please try again later',
        icon: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.red.withOpacity(0.3), width: 1.5),
          ),
          child: Icon(Icons.error_outline, color: Colors.red, size: 24),
        ),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
        borderRadius: 20,
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 3),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dialogPadding = Responsive.getScaledPadding(context, 20.0);
    final screenWidth = Responsive.screenWidth(context);
    final screenHeight = Responsive.screenHeight(context);
    final maxWidth = screenWidth * (screenWidth < 360 ? 0.95 : 0.9);
    final maxHeight = screenHeight * (screenHeight < 700 ? 0.9 : 0.85);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(dialogPadding),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(
                      Responsive.getScaledPadding(context, 20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: _buildImage(),
                            ),
                            Positioned(
                              top: Responsive.getScaledPadding(context, 16),
                              right: Responsive.getScaledPadding(context, 16),
                              child: GestureDetector(
                                onTap: _isSharing ? null : _shareImage,
                                child: Container(
                                  width: Responsive.getScaledSize(context, 48),
                                  height: Responsive.getScaledSize(context, 48),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _isSharing
                                      ? Padding(
                                          padding: EdgeInsets.all(
                                            Responsive.getScaledPadding(
                                              context,
                                              12,
                                            ),
                                          ),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                      : Icon(
                                          Icons.share_rounded,
                                          color: Colors.white,
                                          size: Responsive.getScaledSize(
                                            context,
                                            24,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: Responsive.getScaledPadding(context, 16),
                              left: Responsive.getScaledPadding(context, 16),
                              child: GestureDetector(
                                onTap: () => Get.back(),
                                child: Container(
                                  width: Responsive.getScaledSize(context, 48),
                                  height: Responsive.getScaledSize(context, 48),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: Colors.white,
                                    size: Responsive.getScaledSize(context, 24),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (widget.imageUrl.startsWith('data:')) {
      try {
        final base64String = widget.imageUrl.split(',')[1];
        final imageBytes = base64Decode(base64String);
        return Image.memory(
          Uint8List.fromList(imageBytes),
          fit: BoxFit.contain,
        );
      } catch (e) {
        return Center(
          child: Icon(
            Icons.broken_image,
            size: 80,
            color: Colors.white.withOpacity(0.5),
          ),
        );
      }
    } else {
      return Image.network(
        widget.imageUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              Icons.broken_image,
              size: 80,
              color: Colors.white.withOpacity(0.5),
            ),
          );
        },
      );
    }
  }
}
