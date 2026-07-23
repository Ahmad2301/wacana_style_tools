import 'package:flutter/material.dart';

class ScaleWidget extends StatelessWidget {
  final double metersPerPixel;

  const ScaleWidget({super.key, required this.metersPerPixel});

  @override
  Widget build(BuildContext context) {
    final scaleLength = _calcScale();
    final width = (scaleLength / metersPerPixel).clamp(30.0, 120.0);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: width, height: 2, color: const Color(0xFF212121)),
          const SizedBox(height: 2),
          Text(
            _formatDistance(scaleLength),
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  double _calcScale() {
    if (metersPerPixel <= 1) return 10;
    if (metersPerPixel <= 5) return 20;
    if (metersPerPixel <= 10) return 50;
    if (metersPerPixel <= 50) return 100;
    if (metersPerPixel <= 100) return 200;
    if (metersPerPixel <= 500) return 500;
    if (metersPerPixel <= 1000) return 1000;
    if (metersPerPixel <= 5000) return 2000;
    return 10000;
  }

  String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.toInt()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}
