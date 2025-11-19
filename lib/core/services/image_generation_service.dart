import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ImageGenerationService {
  static final ImageGenerationService _instance =
      ImageGenerationService._internal();
  factory ImageGenerationService() => _instance;
  ImageGenerationService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<List<String>> generateImages({
    required String originalImageUrl,
    required List<String> scenes,
    String? customPrompt,
    int numVariations = 2,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw ImageGenerationException(
          'User not authenticated',
          'unauthenticated',
        );
      }

      if (scenes.isEmpty && (customPrompt == null || customPrompt.isEmpty)) {
        throw ImageGenerationException(
          'Either scenes or custom prompt is required',
          'invalid-argument',
        );
      }

      if (scenes.length > 3) {
        throw ImageGenerationException(
          'Maximum 3 scenes allowed',
          'invalid-argument',
        );
      }

      final callable = _functions.httpsCallable('generateImages');

      HttpsCallableResult result;
      try {
        result = await callable
            .call({
              'originalImageUrl': originalImageUrl,
              'scenes': scenes.isNotEmpty ? scenes : [],
              'numVariations': numVariations,
              if (customPrompt != null && customPrompt.isNotEmpty)
                'customPrompt': customPrompt,
            })
            .timeout(
              const Duration(minutes: 3),
              onTimeout: () {
                throw TimeoutException(
                  'Request timed out after 3 minutes',
                  const Duration(minutes: 3),
                );
              },
            );
      } on TimeoutException {
        throw ImageGenerationException(
          'Request timed out. The generation is taking longer than expected. Please try again.',
          'timeout',
        );
      } catch (e) {
        if (e is ImageGenerationException) {
          rethrow;
        }
        throw ImageGenerationException(
          'Network error: ${e.toString()}',
          'network-error',
        );
      }

      final data = result.data;

      if (data == null) {
        throw ImageGenerationException(
          'No response received from server. Please check your connection and try again.',
          'no-response',
        );
      }

      if (data is! Map<String, dynamic>) {
        throw ImageGenerationException(
          'Invalid response format from server',
          'invalid-response',
        );
      }

      if (data['success'] == true) {
        final images = data['images'];
        if (images == null) {
          throw ImageGenerationException(
            'Response missing images array',
            'missing-images',
          );
        }
        if (images is! List) {
          throw ImageGenerationException(
            'Images field is not an array',
            'invalid-images-format',
          );
        }
        final imageList = images.map((img) => img.toString()).toList();
        if (imageList.isEmpty) {
          throw ImageGenerationException(
            'No images were generated',
            'no-images',
          );
        }
        return imageList;
      } else {
        final errorMessage =
            data['error']?.toString() ?? 'Failed to generate images';
        final errorCode = data['code']?.toString() ?? 'unknown';
        throw ImageGenerationException(errorMessage, errorCode);
      }
    } on ImageGenerationException {
      rethrow;
    } on TimeoutException {
      throw ImageGenerationException(
        'Request timed out. The generation is taking longer than expected.',
        'timeout',
      );
    } on FirebaseFunctionsException catch (e) {
      throw ImageGenerationException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw ImageGenerationException(
        'An unexpected error occurred: ${e.toString()}',
        'unknown',
      );
    }
  }

  String _getErrorMessage(FirebaseFunctionsException e) {
    switch (e.code) {
      case 'unauthenticated':
        return 'Please sign in to generate images';
      case 'invalid-argument':
        return e.message ?? 'Invalid request. Please check your input.';
      case 'internal':
        return 'Service temporarily unavailable. Please try again later.';
      case 'permission-denied':
        return 'You do not have permission to perform this action';
      default:
        return e.message ?? 'Failed to generate images. Please try again.';
    }
  }
}

class ImageGenerationException implements Exception {
  final String message;
  final String code;

  ImageGenerationException(this.message, this.code);

  @override
  String toString() => message;
}
