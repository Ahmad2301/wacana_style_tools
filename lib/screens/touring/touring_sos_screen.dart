import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/firestore_fields.dart';
import '../../providers/live_location_provider.dart';
import '../../providers/providers.dart';
import '../../providers/user_provider.dart';

class TouringSOSScreen extends ConsumerWidget {
  final String touringId;

  const TouringSOSScreen({super.key, required this.touringId});

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: _white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: _primaryRed.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  size: 56,
                  color: _primaryRed,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'SOS Darurat',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Kirim sinyal darurat ke semua anggota touring',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: _textLight, height: 1.5),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () => _sendSOS(context, ref),
                  icon: const Icon(Icons.warning_rounded, size: 24),
                  label: const Text(
                    'Kirim Sinyal SOS',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: _white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () {
                  // Update status to emergency
                  ref
                      .read(locationUpdateNotifierProvider.notifier)
                      .updateMemberStatus(
                        FirestoreFields.memberStatusEmergency,
                      );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Status darurat telah dikirim'),
                      backgroundColor: _primaryRed,
                    ),
                  );
                },
                icon: const Icon(Icons.emergency_rounded, color: Colors.orange),
                label: const Text(
                  'Tandai sebagai Darurat',
                  style: TextStyle(color: Colors.orange),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendSOS(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kirim SOS?'),
        content: const Text(
          'Sinyal darurat akan dikirim ke semua anggota touring. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Kirim SOS',
              style: TextStyle(color: _primaryRed),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final firestore = ref.read(firestoreServiceProvider);
        final uid = ref.read(currentUidProvider);

        if (uid == null) return;

        // Update member status to emergency
        await ref
            .read(locationUpdateNotifierProvider.notifier)
            .updateMemberStatus(FirestoreFields.memberStatusEmergency);

        // Create SOS notification
        await firestore.createNotification({
          FirestoreFields.touringRef: touringId,
          FirestoreFields.type: FirestoreFields.typeSos,
          FirestoreFields.body: 'SOS dari anggota touring!',
          FirestoreFields.createdAt: firestore.serverTimestamp,
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sinyal SOS telah dikirim!'),
              backgroundColor: _primaryRed,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
        }
      }
    }
  }
}
