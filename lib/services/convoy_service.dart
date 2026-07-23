import 'dart:math';

import 'package:geolocator/geolocator.dart';

import '../config/constants.dart';
import '../models/convoy_state.dart';

/// Service untuk Smart Convoy
///
/// Menghitung:
/// - Anggota paling depan (berdasarkan progress menuju tujuan)
/// - Anggota paling belakang
/// - Jarak antar anggota (gap convoy)
/// - Deteksi anggota berhenti terlalu lama
/// - Deteksi anggota keluar jalur
/// - Deteksi anggota tertinggal > 1 km
/// - Deteksi SOS
class ConvoyService {
  /// Menghitung state convoy dari daftar anggota
  static ConvoyState calculateConvoyState({
    required List<Map<String, dynamic>> members,
    required String? leaderUid,
    double? leaderLat,
    double? leaderLng,
    double? destLat,
    double? destLng,
  }) {
    final now = DateTime.now();
    final activeMembers = <Map<String, dynamic>>[];
    final stoppedMembers = <ConvoyMemberInfo>[];
    final offRouteMembers = <ConvoyMemberInfo>[];
    final leftBehindMembers = <ConvoyMemberInfo>[];
    final sosMembers = <ConvoyMemberInfo>[];

    // Filter active members (have valid location, not left)
    for (final member in members) {
      final status = (member['memberStatus'] ?? 'offline').toString();
      final lat = (member['latitude'] as num?)?.toDouble();
      final lng = (member['longitude'] as num?)?.toDouble();

      if (status == 'left' || lat == null || lng == null) continue;

      if (status == 'emergency') {
        sosMembers.add(ConvoyMemberInfo.fromMap(member));
      }

      if (status == 'active' || status == 'paused') {
        activeMembers.add(member);
      }

      // Check stopped
      if (status == 'paused') {
        final stoppedDur = (member['stoppedDuration'] as num?)?.toInt() ?? 0;
        if (stoppedDur > AppConstants.maxStoppedDurationSeconds) {
          stoppedMembers.add(ConvoyMemberInfo.fromMap(member));
        }
      }

      // Check off route
      if (member['isOffRoute'] == true) {
        offRouteMembers.add(ConvoyMemberInfo.fromMap(member));
      }

      // Check left behind (if leader position known)
      if (leaderLat != null &&
          leaderLng != null &&
          member['uid'] != leaderUid &&
          status == 'active') {
        final dist = Geolocator.distanceBetween(leaderLat, leaderLng, lat, lng);
        if (dist > AppConstants.convoyGapWarningMeters) {
          leftBehindMembers.add(ConvoyMemberInfo.fromMap(member));
        }
      }
    }

    // Find front & back members
    ConvoyMemberInfo? frontMember;
    ConvoyMemberInfo? backMember;
    double convoyGap = 0;

    if (activeMembers.length >= 2) {
      // Calculate progress based on distance to destination
      // Member with shortest distance to destination = front
      // Member with longest distance to destination = back
      double minDistToDest = double.infinity;
      double maxDistToDest = 0;

      for (final member in activeMembers) {
        final mlat = (member['latitude'] as num).toDouble();
        final mlng = (member['longitude'] as num).toDouble();
        double distToDest = 0;

        if (destLat != null && destLng != null) {
          distToDest = Geolocator.distanceBetween(mlat, mlng, destLat, destLng);
        } else if (leaderLat != null && leaderLng != null) {
          // Fallback: use distance from leader as reference
          distToDest = Geolocator.distanceBetween(
            mlat,
            mlng,
            leaderLat,
            leaderLng,
          );
        }

        if (distToDest < minDistToDest) {
          minDistToDest = distToDest;
          frontMember = ConvoyMemberInfo.fromMap(member);
        }
        if (distToDest > maxDistToDest) {
          maxDistToDest = distToDest;
          backMember = ConvoyMemberInfo.fromMap(member);
        }
      }

      // Calculate gap between front and back
      if (frontMember != null && backMember != null) {
        convoyGap = Geolocator.distanceBetween(
          frontMember.latitude,
          frontMember.longitude,
          backMember.latitude,
          backMember.longitude,
        );
      }
    }

    return ConvoyState(
      totalMembers: members.length,
      activeMembers: activeMembers.length,
      frontMember: frontMember,
      backMember: backMember,
      convoyGapMeters: convoyGap,
      stoppedMembers: stoppedMembers,
      offRouteMembers: offRouteMembers,
      leftBehindMembers: leftBehindMembers,
      sosMembers: sosMembers,
      lastUpdated: now,
    );
  }

  /// Menghitung progress anggota menuju tujuan (0.0 - 1.0)
  static double calculateProgress({
    required double memberLat,
    required double memberLng,
    required double meetingLat,
    required double meetingLng,
    required double destLat,
    required double destLng,
  }) {
    final totalDist = Geolocator.distanceBetween(
      meetingLat,
      meetingLng,
      destLat,
      destLng,
    );
    if (totalDist <= 0) return 0;

    final traveledDist = Geolocator.distanceBetween(
      meetingLat,
      meetingLng,
      memberLat,
      memberLng,
    );

    return (traveledDist / totalDist).clamp(0.0, 1.0);
  }

  /// Menghitung perkiraan waktu tiba (ETA) dalam menit
  static int calculateETA({
    required double distanceMeters,
    required double averageSpeedKmh,
  }) {
    if (averageSpeedKmh <= 0) return 999;
    final hours = (distanceMeters / 1000) / averageSpeedKmh;
    return (hours * 60).round();
  }

  /// Menghitung jarak dari polyline (sederhana)
  /// Menggunakan jarak tegak lurus ke segmen terdekat
  static double distanceFromPolyline({
    required double pointLat,
    required double pointLng,
    required List<Map<String, double>> polyline,
  }) {
    if (polyline.length < 2) return double.infinity;

    double minDist = double.infinity;

    for (int i = 0; i < polyline.length - 1; i++) {
      final p1 = polyline[i];
      final p2 = polyline[i + 1];

      final dist = _pointToSegmentDistance(
        pointLat,
        pointLng,
        p1['lat']!,
        p1['lng']!,
        p2['lat']!,
        p2['lng']!,
      );

      if (dist < minDist) minDist = dist;
    }

    return minDist;
  }

  /// Jarak titik ke segmen garis (dalam meter)
  static double _pointToSegmentDistance(
    double px,
    double py,
    double ax,
    double ay,
    double bx,
    double by,
  ) {
    final dx = bx - ax;
    final dy = by - ay;

    if (dx == 0 && dy == 0) {
      return Geolocator.distanceBetween(px, py, ax, ay);
    }

    final t = ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy);
    final tClamped = t.clamp(0.0, 1.0);

    final nearestX = ax + tClamped * dx;
    final nearestY = ay + tClamped * dy;

    return Geolocator.distanceBetween(px, py, nearestX, nearestY);
  }
}
