import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/firestore_fields.dart';
import '../../../providers/providers.dart';
import '../../../providers/user_provider.dart';

/// Tab Galeri — Foto Touring
///
/// Fitur:
/// - Grid foto modern
/// - Upload ke Firebase Storage
/// - Klik untuk lihat fullscreen
class TabGalleryWidget extends ConsumerWidget {
  final String touringId;

  const TabGalleryWidget({super.key, required this.touringId});

  static const Color _white = Colors.white;
  static const Color _textLight = Color(0xFF757575);
  static const Color _primaryRed = Color(0xFFE53935);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firestore = ref.read(firestoreServiceProvider);
    final galleryStream = firestore.galleryStream(touringId);

    return StreamBuilder(
      stream: galleryStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final photos = snapshot.data?.docs ?? [];

        if (photos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  size: 64,
                  color: _textLight.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Belum ada foto',
                  style: TextStyle(fontSize: 16, color: _textLight),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Foto akan muncul di sini',
                  style: TextStyle(fontSize: 13, color: _textLight),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: photos.length,
          itemBuilder: (context, index) {
            final photo = photos[index].data();
            final imageUrl = (photo[FirestoreFields.imageUrl] ?? '').toString();

            return GestureDetector(
              onTap: () {
                _showFullScreen(context, imageUrl);
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFullScreen(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: InteractiveViewer(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, size: 48),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
