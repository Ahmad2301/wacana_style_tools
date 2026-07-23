import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/firestore_fields.dart';
import '../../../providers/live_location_provider.dart';

/// Tab Rute
///
/// Menampilkan:
/// - Meeting Point
/// - Waypoint(s)
/// - Destination
/// - Polyline
/// - Jarak, Estimasi, ETA
class TabRouteWidget extends ConsumerWidget {
  final String touringId;

  const TabRouteWidget({super.key, required this.touringId});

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
          return const Center(child: Text('Data touring tidak ditemukan'));
        }

        final meetingPoint = (data[FirestoreFields.meetingPoint] ?? '-')
            .toString();
        final destination = (data[FirestoreFields.destination] ?? '-')
            .toString();
        final mpGeo = data[FirestoreFields.meetingPointGeo] as dynamic;
        final destGeo = data[FirestoreFields.destinationGeo] as dynamic;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Route visualization
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    // Meeting Point
                    _buildRoutePoint(
                      icon: Icons.flag_rounded,
                      color: Colors.green,
                      label: 'Meeting Point',
                      value: meetingPoint,
                      coord: mpGeo != null
                          ? '${mpGeo.latitude.toStringAsFixed(4)}, ${mpGeo.longitude.toStringAsFixed(4)}'
                          : null,
                    ),
                    // Connector line
                    Container(
                      width: 2,
                      height: 30,
                      color: _primaryRed.withValues(alpha: 0.3),
                    ),
                    // Waypoints placeholder
                    if (false) // TODO: implement waypoints
                      Column(
                        children: [
                          _buildRoutePoint(
                            icon: Icons.flag_outlined,
                            color: Colors.orange,
                            label: 'Waypoint',
                            value: 'Waypoint',
                          ),
                          Container(
                            width: 2,
                            height: 30,
                            color: _primaryRed.withValues(alpha: 0.3),
                          ),
                        ],
                      ),
                    // Destination
                    _buildRoutePoint(
                      icon: Icons.location_on_rounded,
                      color: _primaryRed,
                      label: 'Tujuan',
                      value: destination,
                      coord: destGeo != null
                          ? '${destGeo.latitude.toStringAsFixed(4)}, ${destGeo.longitude.toStringAsFixed(4)}'
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stats
              Row(
                children: [
                  _buildStatCard(
                    icon: Icons.straighten_rounded,
                    label: 'Jarak',
                    value: '-- km',
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.access_time_rounded,
                    label: 'Estimasi',
                    value: '-- menit',
                    color: Colors.green,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.navigation_rounded,
                    label: 'ETA',
                    value: '--:--',
                    color: Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Info
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.blue.withValues(alpha: 0.15),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Colors.blue,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Rute ditampilkan sebagai polyline di peta. '
                        'Estimasi akan muncul saat touring dimulai.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildRoutePoint({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    String? coord,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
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
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (coord != null)
                Text(
                  coord,
                  style: const TextStyle(
                    fontSize: 10,
                    color: _textLight,
                    fontFamily: 'monospace',
                  ),
                ),
            ],
          ),
        ),
      ],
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: _textLight),
            ),
          ],
        ),
      ),
    );
  }
}
