import 'package:flutter/material.dart';

import '../../../services/geocoding_service.dart';
import '../../touring/location_search_delegate.dart';

/// Route Planner Sheet
///
/// Leader dapat menentukan:
/// - Meeting Point
/// - Waypoint (opsional)
/// - Destination
///
/// Menggunakan Nominatim search (OpenStreetMap)
class RoutePlannerSheet extends StatefulWidget {
  final String? initialMeetingPoint;
  final String? initialDestination;
  final double? meetingLat;
  final double? meetingLng;
  final double? destLat;
  final double? destLng;

  const RoutePlannerSheet({
    super.key,
    this.initialMeetingPoint,
    this.initialDestination,
    this.meetingLat,
    this.meetingLng,
    this.destLat,
    this.destLng,
  });

  @override
  State<RoutePlannerSheet> createState() => _RoutePlannerSheetState();
}

class _RoutePlannerSheetState extends State<RoutePlannerSheet> {
  final _meetingController = TextEditingController();
  final _destinationController = TextEditingController();
  final _geocoding = GeocodingService();

  double? _meetingLat;
  double? _meetingLng;
  double? _destLat;
  double? _destLng;
  List<Map<String, dynamic>> _waypoints = [];

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    if (widget.initialMeetingPoint != null) {
      _meetingController.text = widget.initialMeetingPoint!;
    }
    if (widget.initialDestination != null) {
      _destinationController.text = widget.initialDestination!;
    }
    _meetingLat = widget.meetingLat;
    _meetingLng = widget.meetingLng;
    _destLat = widget.destLat;
    _destLng = widget.destLng;
  }

  @override
  void dispose() {
    _meetingController.dispose();
    _destinationController.dispose();
    _geocoding.dispose();
    super.dispose();
  }

  Future<void> _searchMeetingPoint() async {
    final result = await showSearch<GeocodingResult?>(
      context: context,
      delegate: LocationSearchDelegate(),
    );
    if (result != null && mounted) {
      setState(() {
        _meetingController.text = result.displayName;
        _meetingLat = result.latitude;
        _meetingLng = result.longitude;
      });
    }
  }

  Future<void> _searchDestination() async {
    final result = await showSearch<GeocodingResult?>(
      context: context,
      delegate: LocationSearchDelegate(),
    );
    if (result != null && mounted) {
      setState(() {
        _destinationController.text = result.displayName;
        _destLat = result.latitude;
        _destLng = result.longitude;
      });
    }
  }

  void _addWaypoint() async {
    final result = await showSearch<GeocodingResult?>(
      context: context,
      delegate: LocationSearchDelegate(),
    );
    if (result != null && mounted) {
      setState(() {
        _waypoints.add({
          'name': result.displayName,
          'lat': result.latitude,
          'lng': result.longitude,
        });
      });
    }
  }

  void _removeWaypoint(int index) {
    setState(() => _waypoints.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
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
                      color: _primaryRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.route_rounded,
                      color: _primaryRed,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Atur Rute',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      Text(
                        'Tentukan titik perjalanan',
                        style: TextStyle(fontSize: 13, color: _textLight),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Meeting Point
              _buildLocationField(
                label: 'Meeting Point',
                icon: Icons.flag_rounded,
                controller: _meetingController,
                onTap: _searchMeetingPoint,
              ),
              const SizedBox(height: 12),

              // Waypoints
              ..._waypoints.asMap().entries.map((entry) {
                final idx = entry.key;
                final wp = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.flag_outlined,
                            color: Colors.orange,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            wp['name'] ?? 'Waypoint ${idx + 1}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: _textDark,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: _textLight,
                          ),
                          onPressed: () => _removeWaypoint(idx),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              // Add waypoint button
              InkWell(
                onTap: _addWaypoint,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add_rounded, color: Colors.orange, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Waypoint (opsional)',
                        style: TextStyle(fontSize: 13, color: Colors.orange),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Destination
              _buildLocationField(
                label: 'Tujuan',
                icon: Icons.location_on_rounded,
                controller: _destinationController,
                onTap: _searchDestination,
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: _white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Simpan Rute',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: _primaryRed, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontSize: 11, color: _textLight),
                  ),
                  Text(
                    controller.text.isNotEmpty
                        ? controller.text
                        : 'Ketuk untuk cari lokasi...',
                    style: TextStyle(
                      fontSize: 14,
                      color: controller.text.isNotEmpty
                          ? _textDark
                          : _textLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.search_rounded, color: _textLight, size: 20),
          ],
        ),
      ),
    );
  }

  void _onSave() {
    Navigator.pop(context, {
      'meetingPoint': _meetingController.text,
      'meetingLat': _meetingLat,
      'meetingLng': _meetingLng,
      'destination': _destinationController.text,
      'destLat': _destLat,
      'destLng': _destLng,
      'waypoints': _waypoints,
    });
  }
}
