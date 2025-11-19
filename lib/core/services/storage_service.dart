import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> uploadImage(File imageFile, String path) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StorageException('User not authenticated', 'unauthenticated');
    }

    if (!await imageFile.exists()) {
      throw StorageException(
        'Image file does not exist at path: ${imageFile.path}',
        'file-not-found',
      );
    }

    final fileSize = await imageFile.length();
    if (fileSize == 0) {
      throw StorageException('Image file is empty', 'empty-file');
    }

    final imageBytes = await imageFile.readAsBytes();
    return _uploadImageData(imageBytes, path);
  }

  Future<String> _uploadImageData(Uint8List imageBytes, String path) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StorageException('User not authenticated', 'unauthenticated');
    }

    final ref = _storage.ref().child(path);
    final metadata = SettableMetadata(
      contentType: 'image/jpeg',
      cacheControl: 'public, max-age=31536000',
    );

    return _uploadWithRetry(ref, imageBytes, metadata);
  }

  Future<String> _uploadWithRetry(
    Reference ref,
    Uint8List data,
    SettableMetadata metadata,
  ) async {
    const maxRetries = 3;
    Exception? lastException;

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        final uploadTask = ref.putData(data, metadata);
        final snapshot = await uploadTask;

        if (snapshot.state != TaskState.success) {
          throw StorageException(
            'Upload incomplete. State: ${snapshot.state}',
            'upload-incomplete',
          );
        }

        final downloadUrl = await snapshot.ref.getDownloadURL();
        if (downloadUrl.isEmpty) {
          throw StorageException(
            'Empty download URL received',
            'url-generation-failed',
          );
        }

        return downloadUrl;
      } on FirebaseException catch (e) {
        lastException = StorageException(
          'Firebase error: ${e.message ?? 'Unknown error'} (${e.code})',
          e.code,
        );

        if (_shouldRetry(e.code, attempt, maxRetries)) {
          await Future.delayed(Duration(seconds: attempt * 2));
          continue;
        }
        rethrow;
      } catch (e) {
        lastException = e is Exception
            ? e
            : Exception('Upload failed: ${e.toString()}');

        final errorStr = e.toString();
        if (_shouldRetry(errorStr, attempt, maxRetries)) {
          await Future.delayed(Duration(seconds: attempt * 2));
          continue;
        }
        rethrow;
      }
    }

    throw lastException ??
        StorageException(
          'Upload failed after $maxRetries attempts',
          'upload-failed-retries-exceeded',
        );
  }

  bool _shouldRetry(dynamic error, int attempt, int maxRetries) {
    if (attempt >= maxRetries) return false;

    final errorStr = error.toString().toLowerCase();
    return errorStr.contains('1017') ||
        errorStr.contains('unknown') ||
        errorStr.contains('network') ||
        errorStr.contains('timeout') ||
        errorStr.contains('connection');
  }

  Future<String> uploadOriginalImage(File imageFile, String imageId) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StorageException('User not authenticated', 'unauthenticated');
    }
    return uploadImage(
      imageFile,
      'users/${user.uid}/images/$imageId/original.jpg',
    );
  }

  Future<String> uploadOriginalImageFromUrl(
    String imageUrl,
    String imageId,
  ) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StorageException('User not authenticated', 'unauthenticated');
    }

    if (imageUrl.isEmpty) {
      throw StorageException('Image URL is empty', 'invalid-argument');
    }

    final imageBytes = await _downloadImageBytes(imageUrl);
    final path = 'users/${user.uid}/images/$imageId/original.jpg';
    return _uploadImageData(Uint8List.fromList(imageBytes), path);
  }

  Future<List<int>> _downloadImageBytes(String imageUrl) async {
    if (imageUrl.startsWith('data:')) {
      try {
        final base64String = imageUrl.split(',')[1];
        return base64Decode(base64String);
      } catch (e) {
        throw StorageException('Invalid base64 image data', 'invalid-format');
      }
    }

    try {
      final response = await http
          .get(Uri.parse(imageUrl))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw StorageException(
          'Failed to download image: HTTP ${response.statusCode}',
          'download-failed',
        );
      }
      if (response.bodyBytes.isEmpty) {
        throw StorageException('Downloaded image is empty', 'empty-image');
      }
      return response.bodyBytes;
    } on http.ClientException catch (e) {
      throw StorageException(
        'Network error while downloading image: ${e.message}',
        'network-error',
      );
    } on TimeoutException {
      throw StorageException(
        'Download timed out after 30 seconds',
        'download-timeout',
      );
    }
  }

  Future<String> uploadGeneratedImageFromUrl(
    String imageUrl,
    String imageId,
    int index,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw StorageException('User not authenticated', 'unauthenticated');
      }

      if (imageUrl.isEmpty) {
        throw StorageException('Image URL is empty', 'invalid-argument');
      }

      List<int> imageBytes;

      if (imageUrl.startsWith('data:')) {
        try {
          final base64String = imageUrl.split(',')[1];
          imageBytes = base64Decode(base64String);
        } catch (e) {
          throw StorageException('Invalid base64 image data', 'invalid-format');
        }
      } else {
        try {
          final response = await http
              .get(Uri.parse(imageUrl))
              .timeout(const Duration(seconds: 30));
          if (response.statusCode != 200) {
            throw StorageException(
              'Failed to download image: HTTP ${response.statusCode}',
              'download-failed',
            );
          }
          imageBytes = response.bodyBytes;
        } on http.ClientException catch (e) {
          throw StorageException(
            'Network error while downloading image: ${e.message}',
            'network-error',
          );
        }
      }

      if (imageBytes.isEmpty) {
        throw StorageException('Downloaded image is empty', 'empty-image');
      }

      final ref = _storage.ref().child(
        'users/${user.uid}/images/$imageId/generated_$index.jpg',
      );
      final uploadTask = ref.putData(
        Uint8List.fromList(imageBytes),
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageException(_getStorageErrorMessage(e), e.code);
    } on StorageException {
      rethrow;
    } catch (e) {
      throw StorageException(
        'Failed to upload generated image: ${e.toString()}',
        'unknown',
      );
    }
  }

  Future<void> deleteImageFromUrl(String imageUrl) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw StorageException('User not authenticated', 'unauthenticated');
      }

      if (imageUrl.isEmpty) {
        throw StorageException('Image URL is empty', 'invalid-argument');
      }

      try {
        final ref = _storage.refFromURL(imageUrl);
        await ref.delete();
      } on FirebaseException catch (e) {
        if (e.code == 'object-not-found') {
          return;
        }
        throw StorageException(_getStorageErrorMessage(e), e.code);
      }
    } on StorageException {
      rethrow;
    } catch (e) {
      throw StorageException(
        'Failed to delete image: ${e.toString()}',
        'unknown',
      );
    }
  }

  String _getStorageErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'unauthenticated':
        return 'Please sign in to upload images';
      case 'unauthorized':
        return 'You do not have permission to upload images';
      case 'canceled':
        return 'Upload was canceled';
      case 'unknown':
        return 'An unexpected error occurred. Please try again.';
      default:
        return e.message ?? 'Failed to upload image. Please try again.';
    }
  }
}

class StorageException implements Exception {
  final String message;
  final String code;

  StorageException(this.message, this.code);

  @override
  String toString() => message;
}
