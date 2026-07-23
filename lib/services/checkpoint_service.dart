import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/constants.dart';
import '../models/checkpoint.dart';

/// Service untuk mengelola Checkpoint dalam Touring
///
/// Fitur:
/// - Membuat checkpoint (SPBU, Rest Area, Masjid, dll)
/// - Mendapatkan stream checkpoint
/// - Menghapus checkpoint (oleh Leader)
/// - Broadcast notifikasi ke anggota
class CheckpointService {
  final FirebaseFirestore _db;

  CheckpointService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _checkpoints(String touringId) =>
      _db
          .collection(AppConstants.touringsCollection)
          .doc(touringId)
          .collection(AppConstants.checkpointsCollection);

  /// Membuat checkpoint baru
  Future<String> createCheckpoint({
    required String touringId,
    required String name,
    required String type,
    required double latitude,
    required double longitude,
    required String createdBy,
  }) async {
    final docRef = await _checkpoints(touringId).add({
      'touringId': touringId,
      'name': name,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
      'isActive': true,
    });

    await docRef.update({'checkpointId': docRef.id});
    return docRef.id;
  }

  /// Mendapatkan stream checkpoint untuk touring
  Stream<List<Checkpoint>> checkpointsStream(String touringId) {
    return _checkpoints(touringId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Checkpoint.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Mendapatkan semua checkpoint sekali (untuk inisialisasi)
  Future<List<Checkpoint>> getCheckpoints(String touringId) async {
    final snap = await _checkpoints(touringId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: false)
        .get();

    return snap.docs
        .map((doc) => Checkpoint.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Menonaktifkan checkpoint (soft delete oleh Leader)
  Future<void> deactivateCheckpoint({
    required String touringId,
    required String checkpointId,
  }) async {
    await _checkpoints(touringId).doc(checkpointId).update({'isActive': false});
  }

  /// Menghapus checkpoint permanen
  Future<void> deleteCheckpoint({
    required String touringId,
    required String checkpointId,
  }) async {
    await _checkpoints(touringId).doc(checkpointId).delete();
  }
}
