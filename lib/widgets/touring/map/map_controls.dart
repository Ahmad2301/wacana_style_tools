import 'package:flutter/material.dart';

/// Floating action buttons untuk kontrol peta
///
/// Tombol:
/// 📍 Lokasi Saya
/// 🧭 Fokus Leader
/// 👥 Tampilkan Semua Anggota
/// ➕ Zoom In
/// ➖ Zoom Out
/// 🗺 Ganti Layer
/// 🎯 Navigasi ke Tujuan
class MapControls extends StatelessWidget {
  final VoidCallback? onMyLocation;
  final VoidCallback? onFocusLeader;
  final VoidCallback? onShowAllMembers;
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback? onChangeLayer;
  final VoidCallback? onNavigateToDestination;

  const MapControls({
    super.key,
    this.onMyLocation,
    this.onFocusLeader,
    this.onShowAllMembers,
    this.onZoomIn,
    this.onZoomOut,
    this.onChangeLayer,
    this.onNavigateToDestination,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildButton(
          icon: Icons.my_location_rounded,
          color: const Color(0xFFE53935),
          label: 'Lokasi Saya',
          onTap: onMyLocation,
        ),
        const SizedBox(height: 8),
        _buildButton(
          icon: Icons.person_pin_rounded,
          color: Colors.amber,
          label: 'Leader',
          onTap: onFocusLeader,
        ),
        const SizedBox(height: 8),
        _buildButton(
          icon: Icons.group_rounded,
          color: Colors.green,
          label: 'Semua',
          onTap: onShowAllMembers,
        ),
        const SizedBox(height: 8),
        _buildButton(
          icon: Icons.add_rounded,
          color: Colors.blue,
          label: 'Zoom In',
          onTap: onZoomIn,
        ),
        const SizedBox(height: 8),
        _buildButton(
          icon: Icons.remove_rounded,
          color: Colors.blue,
          label: 'Zoom Out',
          onTap: onZoomOut,
        ),
        const SizedBox(height: 8),
        _buildButton(
          icon: Icons.layers_rounded,
          color: Colors.purple,
          label: 'Layer',
          onTap: onChangeLayer,
        ),
        const SizedBox(height: 8),
        _buildButton(
          icon: Icons.navigation_rounded,
          color: Colors.teal,
          label: 'Tujuan',
          onTap: onNavigateToDestination,
        ),
      ],
    );
  }

  Widget _buildButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: label,
      child: Material(
        elevation: 3,
        shape: const CircleBorder(),
        color: Colors.white,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 6),
              ],
            ),
            child: Icon(icon, color: color, size: 22),
          ),
        ),
      ),
    );
  }
}
