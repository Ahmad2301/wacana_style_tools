import 'package:flutter/material.dart';

class NavigationBottomPanel extends StatelessWidget {
  final String destinationName;
  final String destinationAddress;
  final int etaMinutes;
  final double distanceMeters;
  final bool isNavigating;
  final VoidCallback? onStartNavigation;
  final VoidCallback? onShareLocation;
  final VoidCallback? onCancelNavigation;

  const NavigationBottomPanel({
    super.key,
    required this.destinationName,
    this.destinationAddress = '',
    required this.etaMinutes,
    required this.distanceMeters,
    this.isNavigating = false,
    this.onStartNavigation,
    this.onShareLocation,
    this.onCancelNavigation,
  });

  @override
  Widget build(BuildContext context) {
    final dist = distanceMeters < 1000
        ? '${distanceMeters.toStringAsFixed(0)} m'
        : '${(distanceMeters / 1000).toStringAsFixed(1)} km';
    final eta = etaMinutes >= 60
        ? '${etaMinutes ~/ 60} j ${etaMinutes % 60} mnt'
        : '$etaMinutes mnt';

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          // Destination
          Row(
            children: [
              const Icon(Icons.place_rounded,
                  color: Color(0xFFE53935), size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destinationName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF212121),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (destinationAddress.isNotEmpty)
                      Text(
                        destinationAddress,
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF757575)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ETA & Distance
          Row(
            children: [
              _chip(Icons.access_time_rounded, eta, const Color(0xFFE53935)),
              const SizedBox(width: 12),
              _chip(Icons.straighten_rounded, dist, Colors.blue),
            ],
          ),
          const SizedBox(height: 16),
          // Buttons
          if (!isNavigating) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: onStartNavigation,
                icon: const Icon(Icons.navigation_rounded),
                label: const Text('Mulai Navigasi',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: onShareLocation,
                icon: const Icon(Icons.share_rounded, size: 18),
                label: const Text('Bagikan Lokasi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE53935),
                  side: const BorderSide(color: Color(0xFFE53935)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ] else ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: onCancelNavigation,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Batalkan Navigasi',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE53935),
                  side: const BorderSide(color: Color(0xFFE53935)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  backgroundColor:
                      const Color(0xFFE53935).withOpacity(0.05),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
