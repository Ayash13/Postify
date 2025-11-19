import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BatchService {
  static final BatchService _instance = BatchService._internal();
  factory BatchService() => _instance;
  BatchService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> getNextBatchId() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw BatchException('User not authenticated', 'unauthenticated');
      }

      final imagesRef = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('images');

      final snapshot = await imagesRef.get();

      int maxBatchNumber = 0;
      for (var doc in snapshot.docs) {
        final batchId = doc.id;
        final batchNumber = int.tryParse(batchId) ?? 0;
        if (batchNumber > maxBatchNumber) {
          maxBatchNumber = batchNumber;
        }
      }

      final nextNumber = maxBatchNumber + 1;
      return nextNumber.toString().padLeft(3, '0');
    } on FirebaseException catch (e) {
      throw BatchException(_getFirestoreErrorMessage(e), e.code);
    } on BatchException {
      rethrow;
    } catch (e) {
      throw BatchException(
        'Failed to get next batch ID: ${e.toString()}',
        'unknown',
      );
    }
  }

  String _getFirestoreErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'unauthenticated':
        return 'Please sign in to get batch ID';
      case 'permission-denied':
        return 'You do not have permission to access batch data';
      case 'unavailable':
        return 'Service temporarily unavailable. Please try again later.';
      case 'deadline-exceeded':
        return 'Request timed out. Please try again.';
      default:
        return e.message ?? 'Failed to get batch ID. Please try again.';
    }
  }
}

class BatchException implements Exception {
  final String message;
  final String code;

  BatchException(this.message, this.code);

  @override
  String toString() => message;
}
