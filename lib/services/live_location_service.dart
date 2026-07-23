import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../config/constants.dart';

/// Service untuk mengelola GPS dan update lokasi ke Firestore
///
/// Optimasi untuk Firebase Spark Plan:
/// - Update setiap 15 detik ATAU jika berpindah >30 meter
/// - Cache posisi terakhir untuk menghindari write berlebihan
class LiveLocationService {
  Position? _lastPosition;
  StreamSubscription<Position>? _positionSubscription;
  Timer? _periodicTimer;
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  Position? get lastPosition => _lastPosition;

  /// Mendapatkan kecepatan terakhir dalam km/h
  double get lastSpeed {
    if (_lastPosition == null) return 0;
    return _lastPosition!.speed; // already in m/s, convert to km/h
  }

  /// Mendapatkan heading terakhir (derajat)
  double get lastHeading {
    if (_lastPosition == null) return 0;
    return _lastPosition!.heading;
  }

  /// Stream posisi GPS dengan filter jarak
  Stream<Position> get positionStream {
    final locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: AppConstants.locationUpdateDistanceMeters.toInt(),
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  /// Mendapatkan posisi saat ini sekali
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan lokasi tidak aktif');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak permanen');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  /// Memulai streaming lokasi dengan callback
  ///
  /// [onLocationUpdate] dipanggil setiap ada update posisi
  /// (baik dari interval 15 detik maupun perpindahan >30m)
  StreamSubscription<Position> startListening({
    required void Function(Position position) onLocationUpdate,
  }) {
    _isRunning = true;

    // 1. Stream dari Geolocator (distance filter 30m)
    final subscription = positionStream.listen(
      (position) {
        _lastPosition = position;
        onLocationUpdate(position);
      },
      onError: (error) {
        // Silent fail — tetap pakai periodic timer sebagai fallback
      },
    );
    _positionSubscription = subscription;

    // 2. Periodic timer 15 detik sebagai fallback + Spark Plan optimization
    _periodicTimer = Timer.periodic(
      Duration(seconds: AppConstants.locationUpdateIntervalSeconds),
      (_) async {
        try {
          final position = await getCurrentPosition();
          final shouldUpdate = _shouldUpdatePosition(position);

          if (shouldUpdate) {
            _lastPosition = position;
            onLocationUpdate(position);
          }
        } catch (_) {
          // Silent fail
        }
      },
    );

    return subscription;
  }

  /// Cek apakah posisi perlu diupdate berdasarkan jarak
  bool _shouldUpdatePosition(Position newPosition) {
    if (_lastPosition == null) return true;

    final distance = Geolocator.distanceBetween(
      _lastPosition!.latitude,
      _lastPosition!.longitude,
      newPosition.latitude,
      newPosition.longitude,
    );

    return distance >= AppConstants.locationUpdateDistanceMeters;
  }

  /// Berhenti mendengarkan lokasi
  void stopListening() {
    _isRunning = false;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  /// Menghitung jarak antara dua posisi (dalam meter)
  static double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  /// Format durasi sejak update terakhir
  static String formatLastUpdate(DateTime? lastUpdate) {
    if (lastUpdate == null) return 'Tidak diketahui';

    final diff = DateTime.now().difference(lastUpdate);

    if (diff.inSeconds < 60) {
      return '${diff.inSeconds} detik';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit';
    } else {
      return '${diff.inHours} jam';
    }
  }

  /// Format kecepatan dari m/s ke km/h
  static double speedToKmh(double speedMs) {
    return speedMs * 3.6;
  }

  /// Format kecepatan untuk ditampilkan
  static String formatSpeed(double speedMs) {
    final kmh = speedToKmh(speedMs);
    if (kmh < 1) return '0 km/h';
    return '${kmh.toStringAsFixed(0)} km/h';
  }

  /// Format heading ke arah mata angin
  static String formatHeading(double heading) {
    if (heading < 22.5) return 'U';
    if (heading < 67.5) return 'TL';
    if (heading < 112.5) return 'T';
    if (heading < 157.5) return 'TG';
    if (heading < 202.5) return 'S';
    if (heading < 247.5) return 'BD';
    if (heading < 292.5) return 'B';
    if (heading < 337.5) return 'BL';
    return 'U';
  }

  /// Membersihkan resource
  void dispose() {
    stopListening();
  }
}
