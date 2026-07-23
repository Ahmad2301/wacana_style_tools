import 'package:flutter/material.dart';

import '../../config/firestore_fields.dart';
import '../../services/live_location_service.dart';

/// Life360-style Member Detail Bottom Sheet
///
/// Menampilkan:
/// - Foto profil + status dot
/// - Nama, Motor, Role
/// - Kecepatan, Jarak dari saya
/// - Baterai, Terakhir update
/// - Status, Arah
/// - Tombol Chat & Navigasi
class MemberBottomSheet extends StatelessWidget {
  final Map<String, dynamic> memberData;
  final String currentUid;
  final String touringId;
  final double? currentLat;
  final double? currentLng;
  final VoidCallback? onCenterMap;
  final VoidCallback? onChat;

  const MemberBottomSheet({
    super.key,
    required this.memberData,
    required this.currentUid,
    required this.touringId,
    this.currentLat,
    this.currentLng,
    this.onCenterMap,
    this.onChat,
  });

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    final photoUrl = (memberData[FirestoreFields.photoUrl] ?? '').toString();
    final name = (memberData[FirestoreFields.name] ?? 'Anggota').toString();
    final motorcycle = (memberData[FirestoreFields.motorcycle] ?? '')
        .toString();
    final status = (memberData[FirestoreFields.memberStatus] ?? '').toString();
    final isLeader = (memberData[FirestoreFields.role] ?? '') == 'leader';
    final isSelf = memberData[FirestoreFields.uid] == currentUid;
    final lastUpdate = (memberData[FirestoreFields.lastUpdate] as dynamic)
        ?.toDate();
    final memberLat = (memberData[FirestoreFields.latitude] as num?)
        ?.toDouble();
    final memberLng = (memberData[FirestoreFields.longitude] as num?)
        ?.toDouble();
    final speed = (memberData[FirestoreFields.speed] as num?)?.toDouble() ?? 0;
    final batteryLevel = (memberData[FirestoreFields.batteryLevel] as num?)
        ?.toDouble();

    // Calculate distance
    String distanceStr = 'Tidak diketahui';
    if (currentLat != null &&
        currentLng != null &&
        memberLat != null &&
        memberLng != null) {
      final distance = LiveLocationService.calculateDistance(
        lat1: currentLat!,
        lon1: currentLng!,
        lat2: memberLat,
        lon2: memberLng,
      );
      if (distance < 1000) {
        distanceStr = '${distance.toStringAsFixed(0)} m';
      } else {
        distanceStr = '${(distance / 1000).toStringAsFixed(1)} km';
      }
    }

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
            children: [
              // Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              // Avatar + Status
              Stack(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: _cardBg,
                    backgroundImage:
                        photoUrl.isNotEmpty && photoUrl != 'default_avatar'
                        ? NetworkImage(photoUrl)
                        : null,
                    child: photoUrl.isEmpty || photoUrl == 'default_avatar'
                        ? const Icon(
                            Icons.person_rounded,
                            size: 44,
                            color: _textLight,
                          )
                        : null,
                  ),
                  // Crown for leader
                  if (isLeader)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          shape: BoxShape.circle,
                          border: Border.all(color: _white, width: 2),
                        ),
                        child: const Center(
                          child: Text('👑', style: TextStyle(fontSize: 14)),
                        ),
                      ),
                    ),
                  // Status dot
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: _statusColor(status),
                        shape: BoxShape.circle,
                        border: Border.all(color: _white, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: _statusColor(status).withOpacity(0.4),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Name
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                  ),
                  if (isSelf) ...[
                    const SizedBox(width: 8),
                    const Text(
                      '(Anda)',
                      style: TextStyle(fontSize: 14, color: _primaryRed),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              // Motorcycle + Leader badge
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (motorcycle.isNotEmpty) ...[
                    const Icon(
                      Icons.motorcycle_rounded,
                      size: 16,
                      color: _textLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      motorcycle,
                      style: const TextStyle(fontSize: 14, color: _textLight),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (isLeader)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: Colors.amber,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Leader',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              // Info cards
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.speed_rounded,
                      label: 'Kecepatan',
                      value: speed > 0
                          ? '${speed.toStringAsFixed(0)} km/h'
                          : 'Berhenti',
                      valueColor: speed > 0 ? Colors.green : Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.straighten_rounded,
                      label: 'Jarak',
                      value: distanceStr,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.battery_std_rounded,
                      label: 'Baterai',
                      value: batteryLevel != null
                          ? '${batteryLevel.toStringAsFixed(0)}%'
                          : '-',
                      valueColor: _batteryColor(batteryLevel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.access_time_rounded,
                      label: 'Terakhir',
                      value: LiveLocationService.formatLastUpdate(lastUpdate),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.circle_rounded,
                      label: 'Status',
                      value: _statusLabel(status),
                      valueColor: _statusColor(status),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.navigation_rounded,
                      label: 'Arah',
                      value: memberData[FirestoreFields.heading] != null
                          ? LiveLocationService.formatHeading(
                              (memberData[FirestoreFields.heading] as num)
                                  .toDouble(),
                            )
                          : '-',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Actions
              Row(
                children: [
                  if (onCenterMap != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCenterMap,
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: const Text(
                          'Lihat di Peta',
                          style: TextStyle(fontSize: 13),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primaryRed,
                          side: const BorderSide(color: _primaryRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  if (onCenterMap != null && onChat != null)
                    const SizedBox(width: 12),
                  if (onChat != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onChat,
                        icon: const Icon(Icons.chat_rounded, size: 18),
                        label: const Text(
                          'Chat',
                          style: TextStyle(fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryRed,
                          foregroundColor: _white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: _textLight),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: _textLight),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: valueColor ?? _textDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'paused':
        return Colors.orange;
      case 'offline':
        return _textLight;
      case 'emergency':
        return _primaryRed;
      default:
        return _textLight;
    }
  }

  Color _batteryColor(double? level) {
    if (level == null) return _textLight;
    if (level > 50) return Colors.green;
    if (level > 20) return Colors.orange;
    return _primaryRed;
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'active':
        return '🟢 Bergerak';
      case 'paused':
        return '🟡 Berhenti';
      case 'offline':
        return '🔴 Offline';
      case 'emergency':
        return '🚨 SOS';
      default:
        return 'Tidak diketahui';
    }
  }
}
