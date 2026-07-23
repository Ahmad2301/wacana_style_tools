import 'dart:math';

import 'package:flutter/material.dart';

import '../../config/firestore_fields.dart';

/// Life360-style Member Marker
///
/// Fitur:
/// - Foto profil bulat dengan border putih + shadow
/// - Indikator status (🟢 active, 🟡 paused, 🔴 offline, 🚨 SOS)
/// - Leader: border merah + icon mahkota 👑
/// - Label nama (singkat jika panjang)
/// - Kecepatan (jika > 5 km/h)
/// - Badge SOS merah berkedip
class MemberMarker extends StatefulWidget {
  final Map<String, dynamic> memberData;
  final bool isSelf;
  final VoidCallback? onTap;

  const MemberMarker({
    super.key,
    required this.memberData,
    this.isSelf = false,
    this.onTap,
  });

  @override
  State<MemberMarker> createState() => _MemberMarkerState();
}

class _MemberMarkerState extends State<MemberMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _sosController;
  late Animation<double> _sosAnimation;

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;

  @override
  void initState() {
    super.initState();
    _sosController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _sosAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _sosController, curve: Curves.easeInOut));

    if (_isSOS) {
      _sosController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(MemberMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isSOS && !_sosController.isAnimating) {
      _sosController.repeat(reverse: true);
    } else if (!_isSOS && _sosController.isAnimating) {
      _sosController.stop();
      _sosController.reset();
    }
  }

  @override
  void dispose() {
    _sosController.dispose();
    super.dispose();
  }

  bool get _isSOS =>
      (widget.memberData[FirestoreFields.memberStatus] ?? '').toString() ==
      'emergency';

  bool get _isLeader =>
      (widget.memberData[FirestoreFields.role] ?? '').toString() == 'leader';

  Color get _statusBorderColor {
    final status = (widget.memberData[FirestoreFields.memberStatus] ?? '')
        .toString();
    switch (status) {
      case 'active':
        return const Color(0xFF4CAF50); // green
      case 'paused':
        return const Color(0xFFFF9800); // orange
      case 'offline':
        return const Color(0xFF9E9E9E); // grey
      case 'emergency':
        return _primaryRed;
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  Color get _statusDotColor {
    final status = (widget.memberData[FirestoreFields.memberStatus] ?? '')
        .toString();
    switch (status) {
      case 'active':
        return const Color(0xFF4CAF50);
      case 'paused':
        return const Color(0xFFFF9800);
      case 'offline':
        return const Color(0xFF9E9E9E);
      case 'emergency':
        return _primaryRed;
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = (widget.memberData[FirestoreFields.photoUrl] ?? '')
        .toString();
    final name = (widget.memberData[FirestoreFields.name] ?? '').toString();
    final speed =
        (widget.memberData[FirestoreFields.speed] as num?)?.toDouble() ?? 0;

    return GestureDetector(
      onTap: widget.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Marker
          AnimatedBuilder(
            animation: _sosAnimation,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: _isLeader ? _primaryRed : _white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _isSOS
                        ? _primaryRed.withOpacity(
                            0.5 + (_sosAnimation.value * 0.5),
                          )
                        : (_isLeader ? Colors.amber : _statusBorderColor),
                    width: _isLeader ? 3 : 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (_isSOS ? _primaryRed : _statusBorderColor)
                          .withOpacity(0.3),
                      blurRadius: 6 + (_sosAnimation.value * 4),
                      spreadRadius: 1 + (_sosAnimation.value * 2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Avatar
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.grey[200],
                      backgroundImage:
                          photoUrl.isNotEmpty && photoUrl != 'default_avatar'
                          ? NetworkImage(photoUrl)
                          : null,
                      child: photoUrl.isEmpty || photoUrl == 'default_avatar'
                          ? Icon(
                              Icons.person_rounded,
                              size: 18,
                              color: _isLeader ? _white : _primaryRed,
                            )
                          : null,
                    ),
                    // Crown for leader
                    if (_isLeader)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.amber,
                            shape: BoxShape.circle,
                            border: Border.all(color: _white, width: 1.5),
                          ),
                          child: const Center(
                            child: Text('👑', style: TextStyle(fontSize: 10)),
                          ),
                        ),
                      ),
                    // Status dot bottom-right
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _statusDotColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: _white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          // Label name
          if (name.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(
                name.length > 10 ? '${name.substring(0, 8)}..' : name,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: _isLeader ? _primaryRed : const Color(0xFF212121),
                ),
              ),
            ),
          // Speed badge
          if (speed > 5)
            Container(
              margin: const EdgeInsets.only(top: 1),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: speed > 60
                    ? Colors.red.withOpacity(0.8)
                    : Colors.green.withOpacity(0.8),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${speed.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          // SOS badge
          if (_isSOS)
            Container(
              margin: const EdgeInsets.only(top: 1),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: _primaryRed,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'SOS',
                style: TextStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
