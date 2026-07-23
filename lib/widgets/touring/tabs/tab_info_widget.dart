import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../config/constants.dart';
import '../../../config/firestore_fields.dart';
import '../../../providers/live_location_provider.dart';

/// Tab Info — Detail Touring
///
/// Menampilkan:
/// - Nama Touring
/// - Leader
/// - Kode Join + QR Code
/// - Tanggal & Jam
/// - Jumlah Anggota
/// - Status
/// - Meeting Point & Destination
class TabInfoWidget extends ConsumerWidget {
  final String touringId;

  const TabInfoWidget({super.key, required this.touringId});

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final touringAsync = ref.watch(touringDocStreamProvider(touringId));

    return touringAsync.when(
      data: (data) {
        if (data == null) {
          return const Center(child: Text('Data tidak ditemukan'));
        }

        final title = (data[FirestoreFields.title] ?? '-').toString();
        final description = (data[FirestoreFields.description] ?? '')
            .toString();
        final meetingPoint = (data[FirestoreFields.meetingPoint] ?? '-')
            .toString();
        final destination = (data[FirestoreFields.destination] ?? '-')
            .toString();
        final inviteCode = (data[FirestoreFields.inviteCode] ?? '-').toString();
        final status = (data[FirestoreFields.status] ?? '').toString();
        final visibility = (data[FirestoreFields.visibility] ?? '').toString();
        final maxMembers = (data[FirestoreFields.maxMembers] ?? 20) as int;
        final memberCount = (data[FirestoreFields.members] ?? 0) as int;

        final date =
            (data[FirestoreFields.date] as dynamic)?.toDate() as DateTime?;
        final departureTime =
            (data[FirestoreFields.departureTime] as dynamic)?.toDate()
                as DateTime?;

        final inviteLink =
            '${AppConstants.appScheme}://${AppConstants.joinPath}/$inviteCode';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // QR Code
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      QrImageView(
                        data: inviteLink,
                        version: QrVersions.auto,
                        size: 140,
                        backgroundColor: _white,
                        eyeStyle: const QrEyeStyle(
                          color: _primaryRed,
                          eyeShape: QrEyeShape.square,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          color: _textDark,
                          dataModuleShape: QrDataModuleShape.square,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        inviteCode,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 6,
                          color: _primaryRed,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Kode Touring',
                        style: TextStyle(fontSize: 12, color: _textLight),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Info cards
              _buildInfoCard(Icons.route_rounded, 'Nama', title),
              if (description.isNotEmpty)
                _buildInfoCard(
                  Icons.description_outlined,
                  'Deskripsi',
                  description,
                ),
              _buildInfoCard(
                Icons.place_rounded,
                'Meeting Point',
                meetingPoint,
              ),
              _buildInfoCard(Icons.location_on_rounded, 'Tujuan', destination),
              if (date != null)
                _buildInfoCard(
                  Icons.calendar_today_rounded,
                  'Tanggal',
                  '${date.day}/${date.month}/${date.year}',
                ),
              if (departureTime != null)
                _buildInfoCard(
                  Icons.access_time_rounded,
                  'Jam Berangkat',
                  '${departureTime.hour.toString().padLeft(2, '0')}:${departureTime.minute.toString().padLeft(2, '0')}',
                ),
              _buildInfoCard(
                Icons.people_rounded,
                'Anggota',
                '$memberCount/$maxMembers',
              ),
              _buildInfoCard(
                Icons.circle_rounded,
                'Status',
                _statusLabel(status),
                valueColor: _statusColor(status),
              ),
              _buildInfoCard(
                Icons.visibility_rounded,
                'Visibilitas',
                visibility == 'public' ? 'Publik' : 'Privat',
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _primaryRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: _primaryRed, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontSize: 11, color: _textLight),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? _textDark,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'planning':
        return Colors.orange;
      case 'ongoing':
        return Colors.green;
      case 'completed':
        return _textLight;
      case 'cancelled':
        return _primaryRed;
      default:
        return _textLight;
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'planning':
        return 'Direncanakan';
      case 'ongoing':
        return 'Berlangsung';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return 'Tidak diketahui';
    }
  }
}
