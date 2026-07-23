import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/firestore_fields.dart';
import '../../providers/live_location_provider.dart';
import '../../providers/providers.dart';
import '../../providers/user_provider.dart';
import '../../services/live_location_service.dart' show LiveLocationService;

class TouringMembersScreen extends ConsumerWidget {
  final String touringId;

  const TouringMembersScreen({super.key, required this.touringId});

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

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
      case 'left':
        return _textLight;
      default:
        return _textLight;
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'active':
        return 'Aktif';
      case 'paused':
        return 'Istirahat';
      case 'offline':
        return 'Offline';
      case 'emergency':
        return 'Darurat';
      case 'left':
        return 'Keluar';
      default:
        return 'Tidak diketahui';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(memberLocationsProvider(touringId));
    final currentUid = ref.read(currentUidProvider);

    return Scaffold(
      backgroundColor: _white,
      body: membersAsync.when(
        data: (members) {
          return RefreshIndicator(
            onRefresh: () async {},
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: members.length + 1, // +1 for header
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildHeader(members.length);
                }

                final member = members[index - 1];
                final isLeader = member[FirestoreFields.role] == 'leader';
                final isSelf = member[FirestoreFields.uid] == currentUid;
                final memberStatus =
                    member[FirestoreFields.memberStatus] as String?;
                final lastUpdate =
                    (member[FirestoreFields.lastUpdate] as dynamic)?.toDate();

                return _buildMemberCard(
                  member: member,
                  isLeader: isLeader,
                  isSelf: isSelf,
                  status: memberStatus,
                  lastUpdate: lastUpdate,
                  onRemove: isLeader && !isSelf
                      ? () => _removeMember(context, ref, member)
                      : null,
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const Icon(Icons.people_rounded, color: _primaryRed, size: 24),
          const SizedBox(width: 8),
          Text(
            'Anggota ($count)',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard({
    required Map<String, dynamic> member,
    required bool isLeader,
    required bool isSelf,
    required String? status,
    required DateTime? lastUpdate,
    required VoidCallback? onRemove,
  }) {
    final name =
        member[FirestoreFields.name] as String? ??
        member[FirestoreFields.uid] as String? ??
        'Anggota';
    final photoUrl = member[FirestoreFields.photoUrl] as String? ?? '';
    final motorcycle = member[FirestoreFields.motorcycle] as String? ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.white,
              backgroundImage:
                  photoUrl.isNotEmpty && photoUrl != 'default_avatar'
                  ? NetworkImage(photoUrl)
                  : null,
              child: photoUrl.isEmpty || photoUrl == 'default_avatar'
                  ? Icon(Icons.person_rounded, color: _textLight)
                  : null,
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      if (isSelf)
                        const Text(
                          ' (Anda)',
                          style: TextStyle(fontSize: 12, color: _primaryRed),
                        ),
                      if (isLeader) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Leader',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (motorcycle.isNotEmpty)
                    Text(
                      motorcycle,
                      style: const TextStyle(fontSize: 13, color: _textLight),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _statusColor(status),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _statusLabel(status),
                        style: TextStyle(
                          fontSize: 12,
                          color: _statusColor(status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (lastUpdate != null) ...[
                        const SizedBox(width: 12),
                        Text(
                          '${LiveLocationService.formatLastUpdate(lastUpdate)} lalu',
                          style: const TextStyle(
                            fontSize: 11,
                            color: _textLight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Remove button (leader only)
            if (onRemove != null)
              IconButton(
                onPressed: onRemove,
                icon: const Icon(
                  Icons.remove_circle_outline_rounded,
                  color: _primaryRed,
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeMember(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> member,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Anggota'),
        content: Text(
          'Yakin ingin menghapus ${member[FirestoreFields.name] ?? "anggota"} dari touring?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: _primaryRed)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final firestore = ref.read(firestoreServiceProvider);
        await firestore.removeMember(
          touringId: touringId,
          uid: member[FirestoreFields.uid] as String,
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
        }
      }
    }
  }
}
