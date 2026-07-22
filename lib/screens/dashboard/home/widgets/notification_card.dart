import 'package:flutter/material.dart';

class NotificationCard extends StatelessWidget {
  final String accountName;
  final String message;
  final String? avatarUrl;

  const NotificationCard({
    super.key,
    required this.accountName,
    required this.message,
    this.avatarUrl,
  });

  static const Color _primaryRed = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFFECECEC),
        borderRadius: BorderRadius.circular(22.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6.0,
            offset: const Offset(0, 1.0),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28.0,
            backgroundColor: Colors.grey.shade400,
            backgroundImage: avatarUrl != null
                ? NetworkImage(avatarUrl!)
                : null,
            child: avatarUrl == null
                ? const Icon(Icons.person, color: Colors.white, size: 28.0)
                : null,
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  accountName,
                  style: const TextStyle(
                    color: _primaryRed,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.0,
                  ),
                ),
                const SizedBox(height: 3.0),
                Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFF212121),
                    fontWeight: FontWeight.w500,
                    fontSize: 14.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
