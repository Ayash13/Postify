import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/utils/responsive.dart';
import '../../widgets/common/frosted_snackbar.dart';
import '../../widgets/dialogs/image_source_dialog.dart';
import '../../widgets/dialogs/available_photos_dialog.dart';
import '../../widgets/home/home_header.dart';
import '../../widgets/home/card_page_view.dart';
import '../../widgets/home/scene_selection_list.dart';
import '../../widgets/home/custom_prompt_field.dart';
import '../../widgets/home/generate_button.dart';
import '../generation/generation_result_screen.dart';
import 'card_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late PageController _pageController;
  final List<CardData> _cards = [CardData(), CardData(), CardData()];
  final List<TextEditingController> _promptControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  int _currentIndex = 0;
  bool _showAllScenes = false;
  final List<bool> _showPromptField = [false, false, false];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85, initialPage: 0);
    _pageController.addListener(() {
      final newIndex = _pageController.page?.round() ?? 0;
      if (newIndex != _currentIndex &&
          newIndex >= 0 &&
          newIndex < _cards.length) {
        setState(() {
          _currentIndex = newIndex;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (var controller in _promptControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _generateAll() async {
    final authService = AuthService();

    if (!authService.isAuthenticated) {
      FrostedSnackbar.show(
        title: 'Authentication Required',
        message: 'Please sign in to generate images',
        icon: Icons.error_outline,
        iconColor: Colors.red,
        duration: const Duration(seconds: 3),
      );
      try {
        await authService.signInAnonymously();
      } catch (e) {
        FrostedSnackbar.show(
          title: 'Error',
          message: 'Failed to sign in: ${e.toString()}',
          icon: Icons.error_outline,
          iconColor: Colors.red,
          backgroundColor: Colors.red.withOpacity(0.15),
          duration: const Duration(seconds: 3),
        );
      }
      return;
    }

    final cardsToGenerate = _cards
        .where(
          (card) =>
              card.image != null &&
              (card.selectedScenes.isNotEmpty || card.customPrompt.isNotEmpty),
        )
        .map((card) => card.copy())
        .toList();

    if (cardsToGenerate.isEmpty) {
      FrostedSnackbar.show(
        title: 'Info',
        message: 'Please add photos and select scenes',
        icon: Icons.info_outline,
        iconColor: Colors.blue,
      );
      return;
    }

    if (cardsToGenerate.length > 3) {
      FrostedSnackbar.show(
        title: 'Warning',
        message: 'You can generate up to 3 photos at once',
        icon: Icons.warning_amber_rounded,
        iconColor: Colors.orange,
      );
      return;
    }

    Get.to(
      () => GenerationResultScreen(cards: cardsToGenerate),
      transition: Transition.downToUp,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  void _toggleScene(int cardIndex, String sceneName) {
    setState(() {
      if (_cards[cardIndex].selectedScenes.contains(sceneName)) {
        _cards[cardIndex].selectedScenes.remove(sceneName);
      } else {
        if (_cards[cardIndex].selectedScenes.length < 3) {
          _cards[cardIndex].selectedScenes.add(sceneName);
        }
      }
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _promptControllers[index].text = _cards[index].customPrompt;
      _showAllScenes = false;
    });
  }

  Future<void> _pickImage(int index) async {
    ImageSourceDialog.show(
      onGalleryTap: () => _pickFromGallery(index),
      onCameraTap: () => _pickFromCamera(index),
      onAvailablePhotosTap: () => _pickFromAvailablePhotos(index),
    );
  }

  Future<void> _pickFromGallery(int index) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker
          .pickImage(
            source: ImageSource.gallery,
            maxWidth: 1024,
            maxHeight: 1024,
            imageQuality: 85,
            requestFullMetadata: true,
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException('Gallery selection timed out');
            },
          );

      if (image != null && mounted) {
        setState(() {
          _cards[index].image = File(image.path);
          _cards[index].originalImageUrl = null;
        });
      }
    } catch (e) {
      if (mounted) {
        FrostedSnackbar.show(
          title: 'Error',
          message:
              'Failed to select image from gallery: ${e.toString().replaceAll('Exception: ', '')}',
          icon: Icons.error_outline,
          iconColor: Colors.red,
          backgroundColor: Colors.red.withOpacity(0.15),
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  Future<void> _pickFromCamera(int index) async {
    try {
      final ImagePicker picker = ImagePicker();

      final XFile? image = await picker
          .pickImage(
            source: ImageSource.camera,
            maxWidth: 1024,
            maxHeight: 1024,
            imageQuality: 85,
            preferredCameraDevice: CameraDevice.rear,
            requestFullMetadata: true,
          )
          .timeout(
            const Duration(seconds: 60),
            onTimeout: () {
              throw TimeoutException('Camera operation timed out');
            },
          );

      if (image != null && mounted) {
        setState(() {
          _cards[index].image = File(image.path);
          _cards[index].originalImageUrl = null;
        });
      }
    } on PlatformException catch (e) {
      if (mounted) {
        String message = 'Camera access denied';
        if (e.code == 'camera_access_denied') {
          message =
              'Camera permission is required to take photos. Please enable it in settings.';
        } else if (e.code == 'camera_unavailable') {
          message = 'Camera is not available on this device.';
        } else if (e.message != null) {
          message = e.message!;
        }

        FrostedSnackbar.show(
          title: 'Camera Error',
          message: message,
          icon: Icons.camera_alt_outlined,
          iconColor: Colors.orange,
          backgroundColor: Colors.orange.withOpacity(0.15),
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      if (mounted) {
        FrostedSnackbar.show(
          title: 'Error',
          message:
              'Failed to open camera: ${e.toString().replaceAll('Exception: ', '').replaceAll('TimeoutException: ', '')}',
          icon: Icons.error_outline,
          iconColor: Colors.red,
          backgroundColor: Colors.red.withOpacity(0.15),
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  Future<void> _pickFromAvailablePhotos(int index) async {
    AvailablePhotosDialog.show(
      onImageSelected: (file, url) {
        if (mounted) {
          setState(() {
            _cards[index].image = file;
            _cards[index].originalImageUrl = url;
          });
        }
      },
    );
  }

  void _removeImage(int index) {
    setState(() {
      _cards[index].image = null;
      _cards[index].originalImageUrl = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = Responsive.screenHeight(context);
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final cardHeight = screenHeight * (screenHeight < 700 ? 0.6 : 0.65);
    final bottomSpacing = Responsive.getScaledPadding(context, 250.0);
    final sectionSpacing = Responsive.getScaledPadding(context, 16.0);
    final bottomMargin = Responsive.getScaledPadding(context, 20.0);

    return Scaffold(
      body: AppTheme.buildGridPattern(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: topPadding + Responsive.getScaledPadding(context, 20),
              ),
              child: const HomeHeader(),
            ),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          height: cardHeight,
                          child: CardPageView(
                            pageController: _pageController,
                            cards: _cards,
                            currentIndex: _currentIndex,
                            onPageChanged: _onPageChanged,
                            onPickImage: _pickImage,
                            onRemoveImage: _removeImage,
                          ),
                        ),
                        SizedBox(height: bottomSpacing),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.only(
                        top: Responsive.getScaledPadding(context, 20),
                        bottom: bottomPadding,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppTheme.backgroundColor.withOpacity(0.98),
                          ],
                          stops: const [0.0, 0.3],
                        ),
                      ),
                      child: Column(
                        children: [
                          SceneSelectionList(
                            currentCard: _cards[_currentIndex],
                            showAllScenes: _showAllScenes,
                            onToggleScene: (sceneName) =>
                                _toggleScene(_currentIndex, sceneName),
                          ),
                          SizedBox(height: sectionSpacing),
                          CustomPromptField(
                            card: _cards[_currentIndex],
                            controller: _promptControllers[_currentIndex],
                            isEditing: _showPromptField[_currentIndex],
                            showAllScenes: _showAllScenes,
                            onStartEdit: () {
                              setState(() {
                                _showPromptField[_currentIndex] = true;
                              });
                            },
                            onSave: () {
                              setState(() {
                                _cards[_currentIndex].customPrompt =
                                    _promptControllers[_currentIndex].text;
                                _showPromptField[_currentIndex] = false;
                              });
                            },
                            onCancel: () {
                              setState(() {
                                _promptControllers[_currentIndex].text =
                                    _cards[_currentIndex].customPrompt;
                                _showPromptField[_currentIndex] = false;
                              });
                            },
                            onShowMore: () {
                              setState(() {
                                _showAllScenes = true;
                              });
                            },
                            onShowLess: () {
                              setState(() {
                                _showAllScenes = false;
                              });
                            },
                          ),
                          SizedBox(height: sectionSpacing),
                          GenerateButton(
                            cards: _cards,
                            onGenerate: _generateAll,
                          ),
                          SizedBox(height: bottomMargin),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
