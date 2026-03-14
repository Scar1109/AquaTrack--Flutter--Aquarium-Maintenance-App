import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/water_test_log_model.dart';
// We'll assume an auth provider will give us current user

final waterTestRepositoryProvider = Provider<WaterTestRepository>((ref) {
  return WaterTestRepository(
    firestore: FirebaseFirestore.instance,
    storage: FirebaseStorage.instance,
  );
});

final pondWaterTestsProvider = StreamProvider.family<List<WaterTestLogModel>, String>((ref, pondId) {
  final repository = ref.watch(waterTestRepositoryProvider);
  return repository.watchWaterTestsForPond(pondId);
});

class WaterTestRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  WaterTestRepository({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
  })  : _firestore = firestore,
        _storage = storage;

  CollectionReference<Map<String, dynamic>> get _logsRef => _firestore.collection('water_logs');

  Stream<List<WaterTestLogModel>> watchWaterTestsForPond(String pondId) {
    return _logsRef
        .where('userId', isEqualTo: 'user1') // Placeholder until AuthProvider is ready
        .where('pondId', isEqualTo: pondId)
        .orderBy('timestamp', descending: true)
        .limit(50) // Scale guard
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WaterTestLogModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<WaterTestLogModel>> watchAllWaterTests() {
    return _logsRef
        .where('userId', isEqualTo: 'user1') // Placeholder until AuthProvider is ready
        .orderBy('timestamp', descending: true)
        .limit(50) // Scale guard
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WaterTestLogModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addWaterTest(WaterTestLogModel log, {File? imageFile}) async {
    String? imageUrl;
    if (imageFile != null) {
      imageUrl = await _uploadImage(log.id, imageFile);
    }
    
    // We update the log with the image URL if available
    final logToSave = log.copyWith(imageUrl: imageUrl);
    await _logsRef.doc(log.id).set(logToSave.toMap());
  }

  Future<void> updateWaterTest(WaterTestLogModel log, {File? newImageFile}) async {
    String? imageUrl = log.imageUrl;
    // Overwrite existing image if a new one is provided
    if (newImageFile != null) {
      imageUrl = await _uploadImage(log.id, newImageFile);
    }

    final logToSave = log.copyWith(imageUrl: imageUrl);
    await _logsRef.doc(log.id).update(logToSave.toMap());
  }

  Future<void> deleteWaterTest(String logId, String? imageUrl) async {
    await _logsRef.doc(logId).delete();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        await _storage.refFromURL(imageUrl).delete();
      } catch (e) {
        // Handle image delete error quietly
      }
    }
  }

  Future<String> _uploadImage(String logId, File imageFile) async {
    final ref = _storage.ref().child('water_logs').child('$logId.jpg');
    final uploadTask = await ref.putFile(imageFile);
    return await uploadTask.ref.getDownloadURL();
  }
}
