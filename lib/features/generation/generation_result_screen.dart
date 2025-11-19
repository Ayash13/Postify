import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../widgets/rounded_icon_button.dart';
import '../../widgets/common/frosted_snackbar.dart';
import '../../widgets/generation/generation_card_tabs.dart';
import '../../widgets/generation/generation_swipeable_cards.dart';
import '../../widgets/generation/generation_loading_shimmer.dart';
import '../../widgets/generation/generation_error_state.dart';
import '../home/card_data.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/image_generation_service.dart';
import '../../core/services/image_data_service.dart';
import '../../core/services/batch_service.dart';
import '../../core/constants/app_constants.dart';

class GenerationResultScreen extends StatefulWidget {
  final List<CardData> cards;

  const GenerationResultScreen({super.key, required this.cards});

  @override
  State<GenerationResultScreen> createState() => _GenerationResultScreenState();
}

class _GenerationResultScreenState extends State<GenerationResultScreen> {
  final List<bool> _isLoading = [];
  final List<List<String>> _generatedImageUrls = [];
  final List<String> _errorMessages = [];
  final List<String?> _batchIds = [];
  int _currentCardIndex = 0;
  PageController? _pageController;
  int _currentVariationIndex = 0;
  final ValueNotifier<double> _swipeOffsetY = ValueNotifier<double>(0.0);
  final ValueNotifier<bool> _isSwiping = ValueNotifier<bool>(false);
  final List<String> _generationStatuses = [];
  final List<double> _generationProgresses = [];
  final Map<int, Timer?> _progressTimers = {};
  final Set<String> _savedImageUrls = {};
  bool _isSaving = false;
  final StorageService _storageService = StorageService();
  final ImageGenerationService _imageGenerationService =
      ImageGenerationService();
  final ImageDataService _imageDataService = ImageDataService();
  final BatchService _batchService = BatchService();

  @override
  void initState() {
    super.initState();
    _isLoading.addAll(List.filled(widget.cards.length, false));
    _generatedImageUrls.addAll(List.filled(widget.cards.length, <String>[]));
    _errorMessages.addAll(List.filled(widget.cards.length, ''));
    _batchIds.addAll(List.filled(widget.cards.length, null));
    _generationStatuses.addAll(List.filled(widget.cards.length, 'Waiting...'));
    _generationProgresses.addAll(List.filled(widget.cards.length, 0.0));
    _initializePageController();

    if (widget.cards.isNotEmpty) {
      _generateImages(0);
    }
  }

  @override
  void dispose() {
    for (var timer in _progressTimers.values) {
      timer?.cancel();
    }
    _progressTimers.clear();
    _pageController?.dispose();
    _swipeOffsetY.dispose();
    _isSwiping.dispose();
    super.dispose();
  }

  void _initializePageController() {
    if (_pageController != null) {
      try {
        if (_pageController!.hasClients) {
          _pageController!.dispose();
        } else {
          _pageController!.dispose();
        }
      } catch (e) {
        // Controller might already be disposed, ignore
      }
    }
    _pageController = PageController(initialPage: 0);
    _currentVariationIndex = 0;
  }

  String _simplifyErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('timeout') || errorString.contains('timed out')) {
      return 'Generation is taking longer than expected. Please try again.';
    }

    if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Connection error. Please check your internet and try again.';
    }

    if (errorString.contains('unauthenticated') ||
        errorString.contains('sign in')) {
      return 'Please sign in to generate images.';
    }

    if (errorString.contains('permission') || errorString.contains('denied')) {
      return 'You don\'t have permission to perform this action.';
    }

    if (errorString.contains('invalid') || errorString.contains('argument')) {
      return 'Invalid request. Please check your input and try again.';
    }

    if (errorString.contains('internal') || errorString.contains('server')) {
      return 'Service temporarily unavailable. Please try again later.';
    }

    if (errorString.contains('storage') || errorString.contains('upload')) {
      return 'Failed to upload image. Please try again.';
    }

    if (errorString.contains('no images') || errorString.contains('empty')) {
      return 'No images were generated. Please try again.';
    }

    return 'Something went wrong. Please try again.';
  }

  Future<void> _generateImages(int cardIndex) async {
    if (cardIndex >= widget.cards.length) return;

    final card = widget.cards[cardIndex];

    final cardImage = card.image;
    final cardOriginalUrl = card.originalImageUrl;
    final cardScenes = List<String>.from(card.selectedScenes);
    final cardPrompt = card.customPrompt;

    if (cardImage == null && cardOriginalUrl == null) {
      setState(() {
        _isLoading[cardIndex] = false;
        _errorMessages[cardIndex] = 'No image selected';
        _generationStatuses[cardIndex] = 'Error';
      });
      _startNextGeneration(cardIndex);
      return;
    }

    setState(() {
      _isLoading[cardIndex] = true;
      _errorMessages[cardIndex] = '';
      _generatedImageUrls[cardIndex] = [];
      _generationStatuses[cardIndex] = 'Preparing...';
      _generationProgresses[cardIndex] = 0.0;
    });

    try {
      final String originalImageUrl;
      String batchId;

      if (cardOriginalUrl != null && cardOriginalUrl.isNotEmpty) {
        setState(() {
          _generationStatuses[cardIndex] = 'Using existing image...';
          _generationProgresses[cardIndex] = 0.3;
        });
        originalImageUrl = cardOriginalUrl;
        batchId = await _batchService.getNextBatchId();
        await _imageDataService.saveOriginalImageToBatch(
          batchId: batchId,
          originalImageUrl: null,
          scenes: cardScenes,
          customPrompt: cardPrompt.isEmpty ? null : cardPrompt,
        );
      } else {
        batchId = await _batchService.getNextBatchId();

        setState(() {
          _generationStatuses[cardIndex] = 'Uploading image...';
          _generationProgresses[cardIndex] = 0.1;
        });

        setState(() {
          _generationStatuses[cardIndex] = 'Uploading image...';
          _generationProgresses[cardIndex] = 0.2;
        });

        try {
          originalImageUrl = await _storageService.uploadOriginalImage(
            cardImage!,
            batchId,
          );

          if (originalImageUrl.isEmpty) {
            throw Exception('Failed to get image URL after upload');
          }

          await Future.delayed(const Duration(milliseconds: 1000));
        } catch (e) {
          throw Exception('Failed to upload image. Please try again.');
        }

        setState(() {
          _generationStatuses[cardIndex] = 'Saving metadata...';
          _generationProgresses[cardIndex] = 0.3;
        });

        await _imageDataService.saveOriginalImageToBatch(
          batchId: batchId,
          originalImageUrl: originalImageUrl,
          scenes: cardScenes,
          customPrompt: cardPrompt.isEmpty ? null : cardPrompt,
        );
      }

      setState(() {
        _generationStatuses[cardIndex] = 'Generating variations...';
        _generationProgresses[cardIndex] = 0.4;
      });

      _simulateProgress(cardIndex);

      List<String> generatedImageUrls;
      try {
        generatedImageUrls = await _imageGenerationService.generateImages(
          originalImageUrl: originalImageUrl,
          scenes: cardScenes,
          customPrompt: cardPrompt.isEmpty ? null : cardPrompt,
          numVariations: 2,
        );
      } finally {
        _progressTimers[cardIndex]?.cancel();
        _progressTimers.remove(cardIndex);
      }

      if (!mounted) return;

      if (cardIndex >= _generatedImageUrls.length ||
          cardIndex >= _isLoading.length) {
        return;
      }

      if (generatedImageUrls.isEmpty) {
        setState(() {
          _isLoading[cardIndex] = false;
          _errorMessages[cardIndex] =
              'No images were generated. Please try again.';
          _generationProgresses[cardIndex] = 0.0;
          _generationStatuses[cardIndex] = 'Error';
        });
        _startNextGeneration(cardIndex);
        return;
      }

      setState(() {
        _isLoading[cardIndex] = false;
        _generatedImageUrls[cardIndex] = generatedImageUrls;
        _batchIds[cardIndex] = batchId;
        _generationProgresses[cardIndex] = 1.0;
        _generationStatuses[cardIndex] = 'Complete!';
        if (cardIndex == _currentCardIndex && _currentVariationIndex == 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                _currentCardIndex == cardIndex &&
                _pageController != null &&
                _pageController!.hasClients) {
              try {
                _pageController!.jumpToPage(0);
              } catch (e) {
                // Ignore if controller is disposed
              }
            }
          });
        }
      });

      _startNextGeneration(cardIndex);
    } catch (e) {
      _progressTimers[cardIndex]?.cancel();
      _progressTimers.remove(cardIndex);

      if (!mounted) return;

      if (cardIndex >= _errorMessages.length ||
          cardIndex >= _isLoading.length) {
        return;
      }

      final errorMessage = _simplifyErrorMessage(e);
      setState(() {
        _isLoading[cardIndex] = false;
        _errorMessages[cardIndex] = errorMessage;
        _generationProgresses[cardIndex] = 0.0;
        _generationStatuses[cardIndex] = 'Error';
      });

      _startNextGeneration(cardIndex);
    }
  }

  void _startNextGeneration(int currentIndex) {
    final nextIndex = currentIndex + 1;
    if (nextIndex < widget.cards.length && mounted) {
      Future.microtask(() {
        if (mounted) {
          _generateImages(nextIndex);
        }
      });
    }
  }

  void _simulateProgress(int cardIndex) {
    _progressTimers[cardIndex]?.cancel();
    _progressTimers[cardIndex] = Timer.periodic(
      const Duration(milliseconds: 500),
      (timer) {
        if (!mounted) {
          timer.cancel();
          _progressTimers.remove(cardIndex);
          return;
        }

        if (cardIndex >= _isLoading.length || !_isLoading[cardIndex]) {
          timer.cancel();
          _progressTimers.remove(cardIndex);
          return;
        }

        if (mounted) {
          setState(() {
            if (_generationProgresses[cardIndex] < 0.9) {
              _generationProgresses[cardIndex] += 0.05;
              if (_generationProgresses[cardIndex] < 0.5) {
                _generationStatuses[cardIndex] = 'Generating 1 of 2...';
              } else {
                _generationStatuses[cardIndex] = 'Generating 2 of 2...';
              }
            } else {
              timer.cancel();
              _progressTimers.remove(cardIndex);
            }
          });
        }
      },
    );
  }

  Future<void> _onAccept() async {
    if (_isSaving) return;

    final cardIndex = _currentCardIndex;
    final variationIndex = _currentVariationIndex;

    if (cardIndex < 0 ||
        cardIndex >= _batchIds.length ||
        cardIndex >= _generatedImageUrls.length) {
      return;
    }

    final batchId = _batchIds[cardIndex];
    final imageUrls = List<String>.from(_generatedImageUrls[cardIndex]);

    if (batchId == null ||
        batchId.isEmpty ||
        imageUrls.isEmpty ||
        variationIndex < 0 ||
        variationIndex >= imageUrls.length) {
      return;
    }

    final generatedImageUrl = imageUrls[variationIndex];

    if (generatedImageUrl.isEmpty) {
      return;
    }

    if (_savedImageUrls.contains(generatedImageUrl)) {
      FrostedSnackbar.show(
        title: 'Info',
        message: 'This image is already saved',
        icon: Icons.info_outline,
        iconColor: Colors.blue,
      );
      _navigateToNextSlide();
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final String finalBatchId = batchId;
      final String finalImageUrl = generatedImageUrl;
      final int finalVariationIndex = variationIndex;
      final int finalCardIndex = cardIndex;

      if (finalBatchId.isEmpty || finalImageUrl.isEmpty) {
        throw Exception('Invalid batch ID or image URL');
      }

      if (finalCardIndex < 0 ||
          finalCardIndex >= _batchIds.length ||
          _batchIds[finalCardIndex] != finalBatchId) {
        throw Exception('Batch ID mismatch. Please try again.');
      }

      final uploadedUrl = await _storageService.uploadGeneratedImageFromUrl(
        finalImageUrl,
        finalBatchId,
        finalVariationIndex,
      );

      await _imageDataService.saveGeneratedImageToBatch(
        batchId: finalBatchId,
        generatedImageUrl: uploadedUrl,
      );

      _savedImageUrls.add(finalImageUrl);

      if (mounted) {
        setState(() {
          _isSaving = false;
        });
        FrostedSnackbar.show(
          title: 'Success',
          message: 'Image saved successfully',
          icon: Icons.check_circle,
          iconColor: Colors.green,
        );
        _navigateToNextSlide();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
        FrostedSnackbar.show(
          title: 'Error',
          message: 'Failed to save image: ${e.toString()}',
          icon: Icons.error_outline,
          iconColor: Colors.red,
          backgroundColor: Colors.red.withOpacity(0.15),
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  void _onReject() {
    final cardIndex = _currentCardIndex;
    final variationIndex = _currentVariationIndex;
    final imageUrls = _generatedImageUrls[cardIndex];

    if (variationIndex >= imageUrls.length) {
      _navigateToNextSlide();
      return;
    }

    setState(() {
      _generatedImageUrls[cardIndex].removeAt(variationIndex);

      if (_generatedImageUrls[cardIndex].isEmpty) {
        _navigateToNext();
      } else {
        if (variationIndex >= _generatedImageUrls[cardIndex].length) {
          _currentVariationIndex = _generatedImageUrls[cardIndex].length - 1;
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              _currentCardIndex == cardIndex &&
              _pageController != null &&
              _pageController!.hasClients) {
            try {
              _pageController!.jumpToPage(_currentVariationIndex);
            } catch (e) {
              // Ignore if controller is disposed
            }
          }
        });
      }
    });
  }

  void _navigateToNextSlide() {
    final cardIndex = _currentCardIndex;
    final imageUrls = _generatedImageUrls[cardIndex];

    if (imageUrls.isNotEmpty && _currentVariationIndex < imageUrls.length - 1) {
      setState(() {
        _currentVariationIndex++;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _currentCardIndex == cardIndex &&
            _pageController != null &&
            _pageController!.hasClients) {
          try {
            _pageController!.animateToPage(
              _currentVariationIndex,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          } catch (e) {
            // Ignore if controller is disposed
          }
        }
      });
    } else {
      _navigateToNext();
    }
  }

  void _navigateToNext() {
    if (_currentCardIndex < widget.cards.length - 1) {
      final oldController = _pageController;
      _swipeOffsetY.value = 0.0;
      _isSwiping.value = false;

      setState(() {
        _currentCardIndex++;
        _currentVariationIndex = 0;
        _pageController = null;
        if (_isLoading[_currentCardIndex] &&
            _generatedImageUrls[_currentCardIndex].isEmpty &&
            _errorMessages[_currentCardIndex].isEmpty) {
          _generateImages(_currentCardIndex);
        }
      });

      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted && oldController != null) {
          try {
            if (oldController.hasClients) {
              oldController.dispose();
            } else {
              oldController.dispose();
            }
          } catch (e) {
            // Ignore disposal errors
          }
        }
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _pageController = PageController(initialPage: 0);
              });
            }
          });
        }
      });
    } else {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          Get.back();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerPadding = Responsive.getScaledPadding(context, 20.0);
    final titleFontSize = Responsive.getScaledFontSize(context, 24.0);
    final subtitleFontSize = Responsive.getScaledFontSize(context, 12.0);

    return Scaffold(
      body: AppTheme.buildGridPattern(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(headerPadding),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Text(
                            _isLoading[_currentCardIndex]
                                ? 'Generating...'
                                : _errorMessages[_currentCardIndex].isNotEmpty
                                ? 'Error'
                                : 'Result',
                            style: TextStyle(
                              fontSize: titleFontSize,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          if (_isLoading[_currentCardIndex] &&
                              widget.cards.length > 1)
                            Padding(
                              padding: EdgeInsets.only(
                                top: Responsive.getScaledPadding(context, 4),
                              ),
                              child: Text(
                                'Photo ${_currentCardIndex + 1} of ${widget.cards.length}',
                                style: TextStyle(
                                  fontSize: subtitleFontSize,
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: RoundedIconButton(
                        icon: Icons.arrow_back_ios_new,
                        onPressed: () => Get.back(),
                        size: Responsive.getScaledSize(context, 48),
                        backgroundColor: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.cards.length > 1)
                GenerationCardTabs(
                  totalCards: widget.cards.length,
                  currentCardIndex: _currentCardIndex,
                  isLoading: _isLoading,
                  errorMessages: _errorMessages,
                  generatedImageUrls: _generatedImageUrls,
                  onTabTap: (index) {
                    if (index == _currentCardIndex) return;

                    _swipeOffsetY.value = 0.0;
                    _isSwiping.value = false;

                    final oldController = _pageController;
                    setState(() {
                      _currentCardIndex = index;
                      _currentVariationIndex = 0;
                      _pageController = null;
                    });

                    Future.delayed(const Duration(milliseconds: 50), () {
                      if (mounted && oldController != null) {
                        try {
                          if (oldController.hasClients) {
                            oldController.dispose();
                          } else {
                            oldController.dispose();
                          }
                        } catch (e) {
                          // Ignore disposal errors
                        }
                      }
                      if (mounted) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            setState(() {
                              _pageController = PageController(initialPage: 0);
                            });
                          }
                        });
                      }
                    });
                  },
                ),
              if (!_isLoading[_currentCardIndex] &&
                  _errorMessages[_currentCardIndex].isEmpty &&
                  _generatedImageUrls[_currentCardIndex].isNotEmpty)
                _buildSceneBadges(),
              Expanded(
                child: _isLoading[_currentCardIndex]
                    ? GenerationLoadingShimmer(
                        status: _generationStatuses[_currentCardIndex],
                        progress: _generationProgresses[_currentCardIndex],
                      )
                    : _errorMessages[_currentCardIndex].isNotEmpty
                    ? GenerationErrorState(
                        errorMessage: _errorMessages[_currentCardIndex],
                        onRetry: () => _generateImages(_currentCardIndex),
                      )
                    : _buildSwipeableCards(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeableCards() {
    if (_currentCardIndex < 0 ||
        _currentCardIndex >= _generatedImageUrls.length) {
      return Center(
        child: Text(
          'No images generated',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: Responsive.getScaledFontSize(context, 14),
          ),
        ),
      );
    }

    final imageUrls = _generatedImageUrls[_currentCardIndex];
    if (imageUrls.isEmpty) {
      return Center(
        child: Text(
          'No images generated',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: Responsive.getScaledFontSize(context, 14),
          ),
        ),
      );
    }

    final currentCard = widget.cards[_currentCardIndex];

    if (_pageController == null) {
      _pageController = PageController(initialPage: _currentVariationIndex);
    }

    return GenerationSwipeableCards(
      key: ValueKey('swipeable_cards_$_currentCardIndex'),
      imageUrls: imageUrls,
      currentVariationIndex: _currentVariationIndex,
      pageController: _pageController!,
      isSwipingNotifier: _isSwiping,
      swipeOffsetYNotifier: _swipeOffsetY,
      isSaving: _isSaving,
      selectedScenes: currentCard.selectedScenes,
      customPrompt: currentCard.customPrompt,
      onPageChanged: (index) {
        if (mounted && index >= 0 && index < imageUrls.length) {
          setState(() {
            _currentVariationIndex = index;
          });
          _swipeOffsetY.value = 0.0;
          _isSwiping.value = false;
        }
      },
      onPanUpdate: (details) {
        if (!mounted) return;
        if (details.delta.dy.abs() > details.delta.dx.abs() * 1.5) {
          if (!_isSwiping.value) {
            _isSwiping.value = true;
          }
          _swipeOffsetY.value += details.delta.dy;
        }
      },
      onPanEnd: (details) {
        if (!mounted) return;
        final threshold = MediaQuery.of(context).size.height * 0.15;
        final currentOffset = _swipeOffsetY.value;
        if (currentOffset.abs() > threshold) {
          if (currentOffset < 0) {
            _onAccept();
          } else {
            _onReject();
          }
        } else {
          _swipeOffsetY.value = 0.0;
          _isSwiping.value = false;
        }
      },
      onAccept: _onAccept,
      onReject: _onReject,
    );
  }

  Widget _buildSceneBadges() {
    final currentCard = widget.cards[_currentCardIndex];
    final hasScenes = currentCard.selectedScenes.isNotEmpty;
    final hasPrompt = currentCard.customPrompt.isNotEmpty;

    if (!hasScenes && !hasPrompt) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.getScaledPadding(context, 20),
        vertical: Responsive.getScaledPadding(context, 12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasScenes)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Responsive.getScaledPadding(context, 8),
              runSpacing: Responsive.getScaledPadding(context, 8),
              children: currentCard.selectedScenes.map((scene) {
                final category = AppConstants.categoryIcons.firstWhere(
                  (cat) => cat['name'] == scene,
                  orElse: () => {'icon': '✨', 'name': scene},
                );
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.getScaledPadding(context, 12),
                    vertical: Responsive.getScaledPadding(context, 8),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        category['icon'] as String,
                        style: TextStyle(
                          fontSize: Responsive.getScaledFontSize(context, 16),
                        ),
                      ),
                      SizedBox(width: Responsive.getScaledPadding(context, 8)),
                      Text(
                        category['name'] as String,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: Responsive.getScaledFontSize(context, 14),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          if (hasScenes && hasPrompt)
            SizedBox(height: Responsive.getScaledPadding(context, 12)),
          if (hasPrompt)
            Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                ),
                padding: EdgeInsets.all(
                  Responsive.getScaledPadding(context, 12),
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      color: AppTheme.textPrimary.withOpacity(0.8),
                      size: Responsive.getScaledFontSize(context, 18),
                    ),
                    SizedBox(width: Responsive.getScaledPadding(context, 10)),
                    Flexible(
                      child: Text(
                        currentCard.customPrompt,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: Responsive.getScaledFontSize(context, 13),
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
