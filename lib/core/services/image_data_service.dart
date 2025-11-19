import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ImageDataService {
  static final ImageDataService _instance = ImageDataService._internal();
  factory ImageDataService() => _instance;
  ImageDataService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveOriginalImageToBatch({
    required String batchId,
    String? originalImageUrl,
    required List<String> scenes,
    String? customPrompt,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw ImageDataException('User not authenticated', 'unauthenticated');
      }

      if (batchId.isEmpty) {
        throw ImageDataException('Batch ID is required', 'invalid-argument');
      }

      final batchData = <String, dynamic>{
        'batchId': batchId,
        'generatedImageUrls': [],
        'scenes': scenes,
        'customPrompt': customPrompt ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      };

      if (originalImageUrl != null && originalImageUrl.isNotEmpty) {
        batchData['originalImageUrl'] = originalImageUrl;
      }

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('images')
          .doc(batchId)
          .set(batchData, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw ImageDataException(_getFirestoreErrorMessage(e), e.code);
    } on ImageDataException {
      rethrow;
    } catch (e) {
      throw ImageDataException(
        'Failed to save original image: ${e.toString()}',
        'unknown',
      );
    }
  }

  Future<void> saveGeneratedImageToBatch({
    required String batchId,
    required String generatedImageUrl,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw ImageDataException('User not authenticated', 'unauthenticated');
      }

      if (batchId.isEmpty) {
        throw ImageDataException('Batch ID is required', 'invalid-argument');
      }

      if (generatedImageUrl.isEmpty) {
        throw ImageDataException(
          'Generated image URL is required',
          'invalid-argument',
        );
      }

      final batchRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('images')
          .doc(batchId);

      await batchRef.update({
        'generatedImageUrls': FieldValue.arrayUnion([generatedImageUrl]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ImageDataException(_getFirestoreErrorMessage(e), e.code);
    } on ImageDataException {
      rethrow;
    } catch (e) {
      throw ImageDataException(
        'Failed to save generated image: ${e.toString()}',
        'unknown',
      );
    }
  }

  Future<void> deleteImageFromBatch({
    required String batchId,
    required String imageUrl,
    bool isOriginal = false,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw ImageDataException('User not authenticated', 'unauthenticated');
      }

      if (batchId.isEmpty) {
        throw ImageDataException('Batch ID is required', 'invalid-argument');
      }

      if (imageUrl.isEmpty) {
        throw ImageDataException('Image URL is required', 'invalid-argument');
      }

      final batchRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('images')
          .doc(batchId);

      if (isOriginal) {
        final batchDoc = await batchRef.get();
        if (batchDoc.exists) {
          final generatedUrls =
              (batchDoc.data()?['generatedImageUrls'] as List<dynamic>?) ?? [];
          if (generatedUrls.isEmpty) {
            await batchRef.delete();
          } else {
            await batchRef.update({
              'originalImageUrl': FieldValue.delete(),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
        }
      } else {
        await batchRef.update({
          'generatedImageUrls': FieldValue.arrayRemove([imageUrl]),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        final batchDoc = await batchRef.get();
        if (batchDoc.exists) {
          final generatedUrls =
              (batchDoc.data()?['generatedImageUrls'] as List<dynamic>?) ?? [];
          final originalUrl = batchDoc.data()?['originalImageUrl']?.toString();
          if (generatedUrls.isEmpty &&
              (originalUrl == null || originalUrl.isEmpty)) {
            await batchRef.delete();
          }
        }
      }
    } on FirebaseException catch (e) {
      throw ImageDataException(_getFirestoreErrorMessage(e), e.code);
    } on ImageDataException {
      rethrow;
    } catch (e) {
      throw ImageDataException(
        'Failed to delete image: ${e.toString()}',
        'unknown',
      );
    }
  }

  Future<Map<String, dynamic>?> findImageDocument(String imageUrl) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw ImageDataException('User not authenticated', 'unauthenticated');
      }

      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('images')
          .get();

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final originalUrl = data['originalImageUrl']?.toString();
        final generatedUrls =
            (data['generatedImageUrls'] as List<dynamic>?) ?? [];

        if (originalUrl == imageUrl) {
          return {'batchId': doc.id, 'isOriginal': true, 'data': data};
        }

        if (generatedUrls.contains(imageUrl)) {
          return {'batchId': doc.id, 'isOriginal': false, 'data': data};
        }
      }

      return null;
    } on FirebaseException catch (e) {
      throw ImageDataException(_getFirestoreErrorMessage(e), e.code);
    } catch (e) {
      throw ImageDataException(
        'Failed to find image document: ${e.toString()}',
        'unknown',
      );
    }
  }

  String _getFirestoreErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'unauthenticated':
        return 'Please sign in to save image data';
      case 'permission-denied':
        return 'You do not have permission to save image data';
      case 'unavailable':
        return 'Service temporarily unavailable. Please try again later.';
      case 'deadline-exceeded':
        return 'Request timed out. Please try again.';
      default:
        return e.message ?? 'Failed to save image data. Please try again.';
    }
  }
}

class ImageDataException implements Exception {
  final String message;
  final String code;

  ImageDataException(this.message, this.code);

  @override
  String toString() => message;
}
