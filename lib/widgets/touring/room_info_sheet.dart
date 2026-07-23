import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/firestore_fields.dart';
import '../../providers/live_location_provider.dart';

class RoomInfoSheet extends ConsumerWidget {
  final String touringId;

  const RoomInfoSheet({super.key, required this.touringId});

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final touringAsync = ref.watch(touringDocStreamProvider(touringId));

    return Container(
      decoration: const BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _primaryRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.info_rounded,
                    color: _primaryRed,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Informasi Touring',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              touringAsync.when(
                data: (data) {
                  if (data == null) {
                    return const Center(child: Text('Touring tidak ditemukan'));
                  }

                  final visibility =
                      data[FirestoreFields.visibility] as String?;
                  final date =
                      (data[FirestoreFields.date] as dynamic)?.toDate()
                          as DateTime?;
                  final departureTime =
                      (data[FirestoreFields.departureTime] as dynamic)?.toDate()
                          as DateTime?;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(
                        icon: Icons.route_rounded,
                        label: 'Nama',
                        value: data[FirestoreFields.title] as String? ?? '-',
                      ),
                      _buildInfoRow(
                        icon: Icons.description_outlined,
                        label: 'Deskripsi',
                        value: () {
                          final desc =
                              data[FirestoreFields.description] as String?;
                          return (desc != null && desc.isNotEmpty)
                              ? desc
                              : 'Tidak ada deskripsi';
                        }(),
                      ),
                      _buildInfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Tujuan',
                        value:
                            data[FirestoreFields.destination] as String? ?? '-',
                      ),
                      _buildInfoRow(
                        icon: Icons.place_rounded,
                        label: 'Meeting Point',
                        value:
                            data[FirestoreFields.meetingPoint] as String? ??
                            '-',
                      ),
                      if (date != null)
                        _buildInfoRow(
                          icon: Icons.calendar_today_rounded,
                          label: 'Tanggal',
                          value: '${date.day}/${date.month}/${date.year}',
                        ),
                      if (departureTime != null)
                        _buildInfoRow(
                          icon: Icons.access_time_rounded,
                          label: 'Jam Berangkat',
                          value:
                              '${departureTime.hour.toString().padLeft(2, '0')}:${departureTime.minute.toString().padLeft(2, '0')}',
                        ),
                      _buildInfoRow(
                        icon: Icons.vpn_key_rounded,
                        label: 'Kode Touring',
                        value:
                            data[FirestoreFields.inviteCode] as String? ?? '-',
                      ),
                      _buildInfoRow(
                        icon: Icons.visibility_rounded,
                        label: 'Visibilitas',
                        value: visibility == 'public' ? 'Publik' : 'Privat',
                        valueColor: visibility == 'public'
                            ? Colors.green
                            : Colors.orange,
                      ),
                      _buildInfoRow(
                        icon: Icons.people_rounded,
                        label: 'Anggota',
                        value:
                            '${data[FirestoreFields.members] as int? ?? 0} orang',
                      ),
                      _buildInfoRow(
                        icon: Icons.people_alt_rounded,
                        label: 'Maksimal Anggota',
                        value:
                            '${data[FirestoreFields.maxMembers] as int? ?? 20} orang',
                      ),
                      _buildInfoRow(
                        icon: Icons.circle_rounded,
                        label: 'Status',
                        value: _statusLabel(
                          data[FirestoreFields.status] as String?,
                        ),
                        valueColor: _statusColor(
                          data[FirestoreFields.status] as String?,
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: _primaryRed),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: _textLight),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? _textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color? _statusColor(String? status) {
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
        return null;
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
