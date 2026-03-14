import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pond_builder/domain/pond_model.dart';

final pondRepositoryProvider = Provider<PondRepository>((ref) {
  return PondRepository(firestore: FirebaseFirestore.instance);
});

final pondsProvider = StreamProvider<List<PondModel>>((ref) {
  // Using a dummy user ID "user1" until full authentication is wired
  return ref.watch(pondRepositoryProvider).watchUserPonds('user1');
});

class PondRepository {
  final FirebaseFirestore _firestore;

  PondRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  CollectionReference<Map<String, dynamic>> get _pondsRef => _firestore.collection('ponds');

  Stream<List<PondModel>> watchUserPonds(String userId) {
    return _pondsRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PondModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addPond(PondModel pond) async {
    await _pondsRef.doc(pond.id).set(pond.toMap());
  }

  Future<void> updatePond(PondModel pond) async {
    await _pondsRef.doc(pond.id).update(pond.toMap());
  }

  Future<void> deletePond(String pondId) async {
    await _pondsRef.doc(pondId).delete();
  }
}
