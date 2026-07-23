import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../config/route_config.dart';

/// Model untuk satu langkah instruksi navigasi
class NavigationStep {
  final String instruction; // "Belok kiri ke Jalan Merdeka"
  final double distance; // meter
  final double duration; // detik
  final String? streetName;
  final String? modifier; // 'left', 'right', 'straight', 'uturn', etc.
  final int? exitNumber; // untuk bundaran (ex: pintu ke-2)
  final LatLng location;
  final String? sign; // icon nama untuk instruksi
  final String? heading;

  const NavigationStep({
    required this.instruction,
    required this.distance,
    required this.duration,
    this.streetName,
    this.modifier,
    this.exitNumber,
    required this.location,
    this.sign,
    this.heading,
  });

  /// Format instruksi untuk voice guidance
  String get voiceInstruction {
    if (distance > 1000) {
      final km = (distance / 1000).toStringAsFixed(1);
      return '$km kilometer lagi, $instruction';
    } else {
      final m = distance.round();
      return '$m meter lagi, $instruction';
    }
  }

  /// Format instruksi pendek (untuk notifikasi)
  String get shortInstruction {
    final parts = instruction.split('. ');
    return parts.isNotEmpty ? parts.last : instruction;
  }
}

/// Model untuk rute
class RouteResult {
  final List<LatLng> geometry; // polyline points
  final double distance; // dalam meter
  final double duration; // dalam detik
  final List<NavigationStep> steps;
  final String? weightName;
  final List<RouteResult>? alternatives;

  const RouteResult({
    required this.geometry,
    required this.distance,
    required this.duration,
    required this.steps,
    this.weightName,
    this.alternatives,
  });

  /// ETA (waktu tiba) dari waktu sekarang
  DateTime get eta => DateTime.now().add(Duration(seconds: duration.round()));

  /// Jarak dalam km
  String get distanceKm {
    if (distance < 1000) return '${distance.round()} m';
    return '${(distance / 1000).toStringAsFixed(1)} km';
  }

  /// Durasi dalam format jam:menit
  String get durationFormatted {
    final minutes = (duration / 60).round();
    if (minutes < 60) return '$minutes menit';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}j ${remainingMinutes}m';
  }
}

/// Service untuk routing menggunakan OSRM (Open Source Routing Machine)
///
/// Gratis, open source, tanpa API key.
/// Menggunakan server publik: https://router.project-osrm.org
class OsrmRoutingService {
  final http.Client _client;

  OsrmRoutingService({http.Client? client})
    : _client = client ?? http.Client();

  /// Hitung rute dari origin ke destination
  ///
  /// [waypoints] adalah titik perantara optional
  /// Returns [RouteResult] dengan geometry, steps, ETA, distance
  Future<RouteResult?> getRoute({
    required LatLng origin,
    required LatLng destination,
    List<LatLng>? waypoints,
    bool alternatives = true,
  }) async {
    try {
      final coordinates = _buildCoordinatesString(origin, destination, waypoints);
      final uri = Uri.parse(
        '${RouteConfig.routeUrl}/$coordinates',
      ).replace(queryParameters: {
        'alternatives': alternatives.toString(),
        'steps': RouteConfig.steps.toString(),
        'geometries': RouteConfig.geometryType,
        'overview': 'full',
        'language': RouteConfig.language,
        'annotations': 'true',
      });

      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'User-Agent': RouteConfig.userAgent,
        },
      );

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return _parseRouteResponse(data);
    } catch (e) {
      return null;
    }
  }

  /// Hitung ulang rute jika user keluar jalur
  Future<RouteResult?> recalculateRoute({
    required LatLng currentPosition,
    required LatLng destination,
    List<LatLng>? waypoints,
  }) async {
    return getRoute(
      origin: currentPosition,
      destination: destination,
      waypoints: waypoints,
      alternatives: false,
    );
  }

  /// Decode encoded polyline dari OSRM (format: polyline5)
  static List<LatLng> decodePolyline(String encoded) {
    final points = <LatLng>[];
    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      int shift = 0;
      int result = 0;
      int byte;

      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1f) << shift;
        shift += 5;
      } while (byte >= 0x20);

      final deltaLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += deltaLat;

      shift = 0;
      result = 0;

      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1f) << shift;
        shift += 5;
      } while (byte >= 0x20);

      final deltaLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += deltaLng;

      points.add(LatLng(lat / 1e5, lng / 1e5));
    }

    return points;
  }

  /// Hitung jarak antara titik GPS dan polyline (untuk deteksi off-route)
  static double distanceToPolyline(LatLng point, List<LatLng> polyline) {
    double minDistance = double.infinity;

    for (int i = 0; i < polyline.length - 1; i++) {
      final distance = _distanceToSegment(point, polyline[i], polyline[i + 1]);
      if (distance < minDistance) {
        minDistance = distance;
      }
    }

    return minDistance;
  }

  /// Cek apakah user keluar dari rute
  static bool isOffRoute(LatLng currentPosition, List<LatLng> routePolyline) {
    final distance = distanceToPolyline(currentPosition, routePolyline);
    return distance > RouteConfig.offRouteThresholdMeters;
  }

  /// Parse response OSRM
  RouteResult? _parseRouteResponse(Map<String, dynamic> data) {
    if (data['code'] != 'Ok') return null;

    final routes = data['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) return null;

    // Parse main route
    final mainRoute = _parseSingleRoute(routes.first as Map<String, dynamic>);
    if (mainRoute == null) return null;

    // Parse alternatives
    if (routes.length > 1) {
      final alternatives = <RouteResult>[];
      for (int i = 1; i < routes.length; i++) {
        final altRoute = _parseSingleRoute(
          routes[i] as Map<String, dynamic>,
        );
        if (altRoute != null) {
          alternatives.add(altRoute);
        }
      }
      if (alternatives.isNotEmpty) {
        return mainRoute.copyWith(alternatives: alternatives);
      }
    }

    return mainRoute;
  }

  RouteResult? _parseSingleRoute(Map<String, dynamic> route) {
    final distance = (route['distance'] as num).toDouble();
    final duration = (route['duration'] as num).toDouble();
    final geometry = route['geometry'] as dynamic;

    List<LatLng> points;
    if (geometry is String) {
      points = decodePolyline(geometry);
    } else if (geometry is Map<String, dynamic>) {
      // GeoJSON format
      points = _parseGeoJsonGeometry(geometry);
    } else {
      return null;
    }

    final steps = _parseSteps(route);

    return RouteResult(
      geometry: points,
      distance: distance,
      duration: duration,
      steps: steps,
      weightName: route['weight_name'] as String?,
    );
  }

  List<NavigationStep> _parseSteps(Map<String, dynamic> route) {
    final steps = <NavigationStep>[];
    final legs = route['legs'] as List<dynamic>? ?? [];

    for (final leg in legs) {
      final legSteps = (leg as Map<String, dynamic>)['steps'] as List<dynamic>? ?? [];
      for (final step in legSteps) {
        final s = step as Map<String, dynamic>;
        final maneuver = s['maneuver'] as Map<String, dynamic>? ?? {};

        steps.add(NavigationStep(
          instruction: s['name'] as String? ?? '',
          distance: (s['distance'] as num?)?.toDouble() ?? 0,
          duration: (s['duration'] as num?)?.toDouble() ?? 0,
          streetName: s['name'] as String?,
          modifier: maneuver['modifier'] as String?,
          exitNumber: maneuver['exit'] as int?,
          location: LatLng(
            (maneuver['location'] as List<dynamic>? ?? [0, 0])[1] as double,
            (maneuver['location'] as List<dynamic>? ?? [0, 0])[0] as double,
          ),
          sign: maneuver['type'] as String?,
          heading: maneuver['bearing_before']?.toString(),
        ));
      }
    }

    return steps;
  }

  List<LatLng> _parseGeoJsonGeometry(Map<String, dynamic> geometry) {
    final points = <LatLng>[];
    final coords = geometry['coordinates'] as List<dynamic>? ?? [];
    for (final coord in coords) {
      final c = coord as List<dynamic>;
      points.add(LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()));
    }
    return points;
  }

  String _buildCoordinatesString(
    LatLng origin,
    LatLng destination,
    List<LatLng>? waypoints,
  ) {
    final parts = <String>['${origin.longitude},${origin.latitude}'];

    if (waypoints != null) {
      for (final wp in waypoints) {
        parts.add('${wp.longitude},${wp.latitude}');
      }
    }

    parts.add('${destination.longitude},${destination.latitude}');
    return parts.join(';');
  }

  /// Distance from point to line segment
  static double _distanceToSegment(LatLng p, LatLng a, LatLng b) {
    final dx = b.longitude - a.longitude;
    final dy = b.latitude - a.latitude;

    if (dx == 0 && dy == 0) {
      return _haversineDistance(p, a);
    }

    final t = ((p.longitude - a.longitude) * dx +
            (p.latitude - a.latitude) * dy) /
        (dx * dx + dy * dy);

    if (t < 0) return _haversineDistance(p, a);
    if (t > 1) return _haversineDistance(p, b);

    final proj = LatLng(a.latitude + t * dy, a.longitude + t * dx);
    return _haversineDistance(p, proj);
  }

  static double _haversineDistance(LatLng p1, LatLng p2) {
    const R = 6371000.0; // Earth radius in meters
    final dLat = _toRadians(p2.latitude - p1.latitude);
    final dLon = _toRadians(p2.longitude - p1.longitude);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(p1.latitude)) *
            cos(_toRadians(p2.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static double _toRadians(double degree) => degree * pi / 180;

  void dispose() {
    _client.close();
  }
}

/// Extension untuk RouteResult copyWith
extension RouteResultCopyWith on RouteResult {
  RouteResult copyWith({
    List<LatLng>? geometry,
    double? distance,
    double? duration,
    List<NavigationStep>? steps,
    String? weightName,
    List<RouteResult>? alternatives,
  }) {
    return RouteResult(
      geometry: geometry ?? this.geometry,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
      steps: steps ?? this.steps,
      weightName: weightName ?? this.weightName,
      alternatives: alternatives ?? this.alternatives,
    );
  }
}

