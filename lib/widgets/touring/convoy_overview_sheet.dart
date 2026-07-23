import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/constants.dart';
import '../../config/firestore_fields.dart';
import '../../providers/live_location_provider.dart';
import '../../providers/providers.dart';
import '../../services/live_location_service.dart';

/// Smart Convoy Overview Sheet
///
/// Leader dapat melihat:
/// - Jumlah anggota
/// - Anggota paling depan
/// - Anggota paling belakang
/// - Jarak antar anggota
/// - Peringatan jika ada anggota tertinggal > 1 km
class ConvoyOverviewSheet extends ConsumerWidget {
  final String touringId;
  final double? currentLat;
  final double? currentLng;

  const ConvoyOverviewSheet({
    super.key,
    required this.touringId,
    this.currentLat,
    this.currentLng,
  });

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(memberLocationsProvider(touringId));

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
              // Title
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.route_rounded,
                      color: Colors.blue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart Convoy',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      Text(
                        'Informasi rombongan realtime',
                        style: TextStyle(fontSize: 13, color: _textLight),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              membersAsync.when(
                data: (members) {
                  final activeMembers = members
                      .where(
                        (m) =>
                            m[FirestoreFields.memberStatus] ==
                                FirestoreFields.memberStatusActive &&
                            m[FirestoreFields.latitude] != null &&
                            m[FirestoreFields.longitude] != null,
                      )
                      .toList();

                  // Find front (most advanced toward destination)
                  // Find back (farthest behind)
                  Map<String, dynamic>? frontMember;
                  Map<String, dynamic>? backMember;
                  double maxDistance = 0;
                  double totalDistance = 0;
                  int offRouteCount = 0;
                  int stoppedCount = 0;
                  List<Map<String, dynamic>> leftBehind = [];

                  if (activeMembers.length >= 2) {
                    // Calculate pairwise distances to find front and back
                    // For simplicity, find min/max lat (assuming south-north movement)
                    activeMembers.sort((a, b) {
                      final latA = (a[FirestoreFields.latitude] as num)
                          .toDouble();
                      final latB = (b[FirestoreFields.latitude] as num)
                          .toDouble();
                      return latA.compareTo(latB);
                    });
                    frontMember = activeMembers.last;
                    backMember = activeMembers.first;

                    // Calculate max distance between front and back
                    if (currentLat != null && currentLng != null) {
                      for (final member in activeMembers) {
                        final lat = (member[FirestoreFields.latitude] as num)
                            .toDouble();
                        final lng = (member[FirestoreFields.longitude] as num)
                            .toDouble();
                        final dist = LiveLocationService.calculateDistance(
                          lat1: currentLat!,
                          lon1: currentLng!,
                          lat2: lat,
                          lon2: lng,
                        );
                        totalDistance += dist;
                        if (dist > maxDistance) maxDistance = dist;

                        // Check if member is off route
                        if (member[FirestoreFields.isOffRoute] == true) {
                          offRouteCount++;
                        }

                        // Check if member is stopped too long
                        final stoppedDur =
                            (member[FirestoreFields.stoppedDuration] as num?)
                                ?.toInt() ??
                            0;
                        if (stoppedDur >
                            AppConstants.maxStoppedDurationSeconds) {
                          stoppedCount++;
                        }

                        // Check if member is left behind (> 1 km from leader)
                        if (dist > AppConstants.convoyGapWarningMeters &&
                            member[FirestoreFields.role] != 'leader') {
                          leftBehind.add(member);
                        }
                      }
                    }
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stats row
                      Row(
                        children: [
                          _buildStatCard(
                            icon: Icons.people_rounded,
                            label: 'Total',
                            value: '${activeMembers.length}',
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.speed_rounded,
                              label: 'Rata-rata',
                              value: '-- km/h',
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Front & Back members
                      if (frontMember != null || backMember != null) ...[
                        if (frontMember != null)
                          _buildMemberRow(
                            icon: Icons.arrow_upward_rounded,
                            iconColor: Colors.green,
                            label: 'Paling Depan',
                            member: frontMember!,
                          ),
                        const SizedBox(height: 8),
                        if (backMember != null)
                          _buildMemberRow(
                            icon: Icons.arrow_downward_rounded,
                            iconColor: Colors.orange,
                            label: 'Paling Belakang',
                            member: backMember!,
                          ),
                        const SizedBox(height: 16),
                      ],

                      // Warnings
                      if (offRouteCount > 0)
                        _buildWarningCard(
                          icon: Icons.warning_amber_rounded,
                          color: Colors.orange,
                          message: '$offRouteCount anggota keluar dari rute',
                        ),
                      if (stoppedCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _buildWarningCard(
                            icon: Icons.pause_circle_rounded,
                            color: Colors.orange,
                            message:
                                '$stoppedCount anggota berhenti terlalu lama',
                          ),
                        ),
                      if (leftBehind.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _buildWarningCard(
                            icon: Icons.warning_rounded,
                            color: _primaryRed,
                            message:
                                '${leftBehind.length} anggota tertinggal > 1 km!',
                          ),
                        ),

                      if (offRouteCount == 0 &&
                          stoppedCount == 0 &&
                          leftBehind.isEmpty &&
                          activeMembers.isNotEmpty)
                        _buildWarningCard(
                          icon: Icons.check_circle_rounded,
                          color: Colors.green,
                          message: 'Semua anggota dalam rombongan',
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

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(fontSize: 12, color: _textLight)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Map<String, dynamic> member,
  }) {
    final name = member[FirestoreFields.name] as String? ?? 'Anggota';
    final speed = (member[FirestoreFields.speed] as num?)?.toDouble() ?? 0;

    return Container(
      padding: const EdgeInsets.all(12),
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
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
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
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${speed.toStringAsFixed(0)} km/h',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: speed > 0 ? Colors.green : _textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningCard({
    required IconData icon,
    required Color color,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
