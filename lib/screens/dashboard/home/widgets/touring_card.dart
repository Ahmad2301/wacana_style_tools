import 'package:flutter/material.dart';

import '../../../../models/touring.dart';

class TouringCard extends StatelessWidget {
  final Touring touring;
  final VoidCallback? onTap;

  const TouringCard({super.key, required this.touring, this.onTap});

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Status indicator
            Container(
              width: 4,
              height: 56,
              decoration: BoxDecoration(
                color: _statusColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 14),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    touring.title,
                    style: const TextStyle(
                      color: _textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: _textLight,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          touring.destination,
                          style: const TextStyle(
                            color: _textLight,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.people_outline,
                        size: 14,
                        color: _textLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${touring.memberCount} anggota',
                        style: const TextStyle(color: _textLight, fontSize: 13),
                      ),
                      const SizedBox(width: 16),
                      _buildStatusChip(),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: _textLight),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _statusColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        touring.status.label,
        style: TextStyle(
          color: _statusColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Color get _statusColor {
    switch (touring.status) {
      case TouringStatus.planning:
        return Colors.orange;
      case TouringStatus.ongoing:
        return Colors.green;
      case TouringStatus.completed:
        return _textLight;
      case TouringStatus.cancelled:
        return _primaryRed;
    }
  }
}
