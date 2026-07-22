import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

/// Generic Firebase Storage Service
///
/// Dapat digunakan untuk upload:
/// - Avatar profil
/// - Foto galeri touring
/// - Dokumen
/// - Chat images
class StorageService {
  final FirebaseStorage _storage;

  StorageService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  /// Upload file dari path lokal ke Firebase Storage
  ///
  /// [path] adalah path Storage (contoh: 'avatars/user123.jpg')
  /// [file] adalah File lokal yang akan diupload
  ///
  /// Returns download URL string
  Future<String> uploadFile({required String path, required File file}) async {
    final ref = _storage.ref().child(path);
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  /// Upload bytes (misal dari kamera/gallery picker)
  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    String? contentType,
  }) async {
    final ref = _storage.ref().child(path);
    final metadata = SettableMetadata(contentType: contentType);
    final uploadTask = ref.putData(bytes, metadata);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  /// Delete file di path tertentu
  Future<void> deleteFile(String path) async {
    final ref = _storage.ref().child(path);
    await ref.delete();
  }

  /// Mendapatkan download URL tanpa upload
  Future<String> getDownloadUrl(String path) async {
    final ref = _storage.ref().child(path);
    return await ref.getDownloadURL();
  }

  /// Generate unique path untuk avatar user
  static String avatarPath(String uid, String extension) {
    return 'avatars/$uid/profile.$extension';
  }

  /// Generate unique path untuk gallery foto
  static String galleryPath(
    String touringId,
    String imageId,
    String extension,
  ) {
    return 'gallery/$touringId/$imageId.$extension';
  }

  /// Generate unique path untuk dokumen
  static String documentPath(String touringId, String fileName) {
    return 'documents/$touringId/$fileName';
  }

  /// Generate unique path untuk chat image
  static String chatImagePath(
    String touringId,
    String messageId,
    String extension,
  ) {
    return 'chat/$touringId/$messageId.$extension';
  }
}
