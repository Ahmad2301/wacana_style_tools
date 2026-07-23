import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/firestore_fields.dart';
import '../../../providers/live_location_provider.dart';
import '../../../providers/user_provider.dart';
import '../../../services/live_location_service.dart';
import '../../../providers/providers.dart';

/// Tab Anggota
///
/// Menampilkan daftar anggota dengan:
/// - Foto, Nama, Motor
/// - Status, Kecepatan, Jarak dari saya
/// - Progress menuju tujuan
/// - Klik → map fokus ke anggota tersebut
class TabMembersWidget extends ConsumerWidget {
  final String touringId;
  final void Function(double lat, double lng)? onMemberTap;

  const TabMembersWidget({
    super.key,
    required this.touringId,
    this.onMemberTap,
  });

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(memberLocationsProvider(touringId));
    final currentUid = ref.read(currentUidProvider);

    return membersAsync.when(
      data: (members) {
        final activeMembers = members
            .where(
              (m) =>
                  m[FirestoreFields.memberStatus] !=
                  FirestoreFields.memberStatusLeft,
            )
            .toList();

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: activeMembers.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildHeader(activeMembers.length);
            }
            final member = activeMembers[index - 1];
            return _buildMemberCard(context, ref, member, currentUid);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.people_rounded, color: _primaryRed, size: 22),
          const SizedBox(width: 8),
          Text(
            '$count Anggota',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          const Spacer(),
          Text(
            'Klik untuk fokus',
            style: TextStyle(
              fontSize: 11,
              color: _textLight.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> member,
    String? currentUid,
  ) {
    final uid = (member[FirestoreFields.uid] ?? '').toString();
    final name = (member[FirestoreFields.name] ?? 'Anggota').toString();
    final photoUrl = (member[FirestoreFields.photoUrl] ?? '').toString();
    final motorcycle = (member[FirestoreFields.motorcycle] ?? '').toString();
    final isLeader = (member[FirestoreFields.role] ?? '') == 'leader';
    final isSelf = uid == currentUid;
    final status = (member[FirestoreFields.memberStatus] ?? '').toString();
    final speed = (member[FirestoreFields.speed] as num?)?.toDouble() ?? 0;
    final lastUpdate = (member[FirestoreFields.lastUpdate] as dynamic)
        ?.toDate();
    final memberLat = (member[FirestoreFields.latitude] as num?)?.toDouble();
    final memberLng = (member[FirestoreFields.longitude] as num?)?.toDouble();
    final battery = (member[FirestoreFields.batteryLevel] as num?)?.toDouble();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          if (memberLat != null && memberLng != null && onMemberTap != null) {
            onMemberTap!(memberLat, memberLng);
          }
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              // Avatar
              Stack(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    backgroundImage:
                        photoUrl.isNotEmpty && photoUrl != 'default_avatar'
                        ? NetworkImage(photoUrl)
                        : null,
                    child: photoUrl.isEmpty || photoUrl == 'default_avatar'
                        ? Icon(
                            Icons.person_rounded,
                            color: _primaryRed,
                            size: 24,
                          )
                        : null,
                  ),
                  if (isLeader)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          shape: BoxShape.circle,
                          border: Border.all(color: _white, width: 1.5),
                        ),
                        child: const Center(
                          child: Text('👑', style: TextStyle(fontSize: 10)),
                        ),
                      ),
                    ),
                  // Status dot
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _statusColor(status),
                        shape: BoxShape.circle,
                        border: Border.all(color: _white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSelf) ...[
                          const SizedBox(width: 4),
                          const Text(
                            '(Anda)',
                            style: TextStyle(fontSize: 11, color: _primaryRed),
                          ),
                        ],
                      ],
                    ),
                    if (motorcycle.isNotEmpty)
                      Text(
                        motorcycle,
                        style: const TextStyle(fontSize: 12, color: _textLight),
                      ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _statusColor(status),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _statusLabel(status),
                          style: TextStyle(
                            fontSize: 11,
                            color: _statusColor(status),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (speed > 0) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.speed_rounded,
                            size: 12,
                            color: _textLight,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${speed.toStringAsFixed(0)} km/h',
                            style: const TextStyle(
                              fontSize: 11,
                              color: _textLight,
                            ),
                          ),
                        ],
                        if (battery != null) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.battery_std_rounded,
                            size: 12,
                            color: _batteryColor(battery),
                          ),
                          Text(
                            '${battery.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11,
                              color: _batteryColor(battery),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (lastUpdate != null)
                      Text(
                        '${LiveLocationService.formatLastUpdate(lastUpdate)} lalu',
                        style: const TextStyle(fontSize: 10, color: _textLight),
                      ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: _textLight,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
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

  Color _batteryColor(double level) {
    if (level > 50) return Colors.green;
    if (level > 20) return Colors.orange;
    return _primaryRed;
  }

  String _statusLabel(String status) {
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
