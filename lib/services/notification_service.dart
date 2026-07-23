import 'package:flutter/material.dart';

/// Service untuk menampilkan notifikasi lokal di dalam aplikasi
/// Karena menggunakan Firebase Spark Plan, kita tidak menggunakan FCM
/// Notifikasi ditampilkan sebagai SnackBar atau Overlay
class NotificationService {
  static GlobalKey<ScaffoldMessengerState>? messengerKey;

  /// Inisialisasi messenger key
  static void init(GlobalKey<ScaffoldMessengerState> key) {
    messengerKey = key;
  }

  /// Menampilkan notifikasi SnackBar
  static void showNotification({
    required String title,
    required String message,
    IconData icon = Icons.notifications_rounded,
    Color color = Colors.blue,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = messengerKey?.currentState;
    if (messenger == null) return;

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(message, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: duration,
      ),
    );
  }

  /// Notifikasi anggota tiba di meeting point
  static void showArrivedAtMeetingPoint(String memberName) {
    showNotification(
      title: 'Tiba di Meeting Point',
      message: '$memberName telah tiba di titik kumpul',
      icon: Icons.location_on_rounded,
      color: Colors.green,
    );
  }

  /// Notifikasi anggota tiba di tujuan
  static void showArrivedAtDestination(String memberName) {
    showNotification(
      title: 'Tiba di Tujuan',
      message: '$memberName telah tiba di tujuan',
      icon: Icons.flag_rounded,
      color: Colors.green,
    );
  }

  /// Notifikasi anggota keluar dari rombongan
  static void showMemberLeftConvoy(String memberName) {
    showNotification(
      title: 'Keluar dari Rombongan',
      message: '$memberName tertinggal lebih dari 1 km',
      icon: Icons.warning_amber_rounded,
      color: Colors.orange,
    );
  }

  /// Notifikasi SOS
  static void showSOSAlert(String memberName) {
    showNotification(
      title: '🚨 SOS DARURAT',
      message: '$memberName membutuhkan bantuan!',
      icon: Icons.warning_rounded,
      color: Colors.red,
      duration: const Duration(seconds: 10),
    );
  }

  /// Notifikasi anggota bergabung
  static void showMemberJoined(String memberName) {
    showNotification(
      title: 'Anggota Baru',
      message: '$memberName bergabung ke touring',
      icon: Icons.person_add_rounded,
      color: Colors.blue,
    );
  }
}
