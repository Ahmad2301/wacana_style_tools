import 'package:flutter/material.dart';
import '../../services/live_location_service.dart';

class NavigationTopCard extends StatelessWidget {
  final String destinationName;
  final int etaMinutes;
  final double distanceMeters;
  final double speedKmh;
  final String currentStreet;
  final String nextInstruction;
  final double nextInstructionDistance;

  const NavigationTopCard({
    super.key,
    required this.destinationName,
    required this.etaMinutes,
    required this.distanceMeters,
    required this.speedKmh,
    this.currentStreet = '',
    this.nextInstruction = '',
    this.nextInstructionDistance = 0,
  });

  @override
  Widget build(BuildContext context) {
    final distanceStr = distanceMeters < 1000
        ? '${distanceMeters.toStringAsFixed(0)} m'
        : '${(distanceMeters / 1000).toStringAsFixed(1)} km';

    final etaStr = etaMinutes >= 60
        ? '${etaMinutes ~/ 60} j ${etaMinutes % 60} mnt'
        : '$etaMinutes mnt';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Baris 1: Tujuan + ETA
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: Color(0xFFE53935), size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  destinationName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF212121),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  etaStr,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE53935),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Baris 2: Distance + Speed + Street
          Row(
            children: [
              Icon(Icons.straighten_rounded, size: 13, color: Colors.grey[600]),
              const SizedBox(width: 3),
              Text(
                distanceStr,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              const SizedBox(width: 12),
              Icon(Icons.speed_rounded, size: 13, color: Colors.grey[600]),
              const SizedBox(width: 3),
              Text(
                LiveLocationService.formatSpeed(speedKmh),
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              if (currentStreet.isNotEmpty) ...[
                const SizedBox(width: 12),
                Icon(Icons.signpost_rounded, size: 13, color: Colors.grey[600]),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    currentStreet,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          // Baris 3: Instruksi berikutnya
          if (nextInstruction.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.turn_slight_right_rounded, size: 14, color: Colors.blue),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      nextInstructionDistance > 0
                          ? '${nextInstructionDistance.toStringAsFixed(0)} m — $nextInstruction'
                          : nextInstruction,
                      style: const TextStyle(fontSize: 11, color: Colors.blue),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
