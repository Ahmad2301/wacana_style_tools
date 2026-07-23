import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_compass/flutter_compass.dart';

enum LocationServiceStatus {
  initialized,
  gpsDisabled,
  permissionDenied,
  permissionDeniedForever,
  noInternet,
  error,
}

class LocationService {
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<CompassEvent>? _compassSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Position? _lastPosition;
  double _lastHeading = 0;
  bool _isRunning = false;
  bool _hasInternet = true;

  final _statusController = StreamController<LocationServiceStatus>.broadcast();
  Stream<LocationServiceStatus> get statusStream => _statusController.stream;

  final _positionController = StreamController<LatLng>.broadcast();
  Stream<LatLng> get positionStream => _positionController.stream;

  final _headingController = StreamController<double>.broadcast();
  Stream<double> get headingStream => _headingController.stream;

  Position? get lastPosition => _lastPosition;
  double get lastHeading => _lastHeading;
  double get lastSpeed => _lastPosition?.speed ?? 0;
  bool get isRunning => _isRunning;
  bool get hasInternet => _hasInternet;

  Future<bool> checkAndRequestPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _statusController.add(LocationServiceStatus.gpsDisabled);
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _statusController.add(LocationServiceStatus.permissionDenied);
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _statusController.add(LocationServiceStatus.permissionDeniedForever);
      return false;
    }

    return true;
  }

  Future<void> start({
    LocationAccuracy accuracy = LocationAccuracy.high,
    int distanceFilterMeters = 5,
  }) async {
    if (_isRunning) return;

    final hasPermission = await checkAndRequestPermissions();
    if (!hasPermission) return;

    _isRunning = true;
    _statusController.add(LocationServiceStatus.initialized);

    // GPS Position Stream
    final locationSettings = LocationSettings(
      accuracy: accuracy,
      distanceFilter: distanceFilterMeters,
    );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (position) {
        _lastPosition = position;
        _positionController.add(LatLng(position.latitude, position.longitude));
      },
      onError: (error) {
        _statusController.add(LocationServiceStatus.error);
      },
    );

    // Compass Stream
    try {
      _compassSubscription = FlutterCompass.events!.listen(
        (event) {
          if (event.heading != null) {
            _lastHeading = event.heading!;
            _headingController.add(event.heading!);
          }
        },
      );
    } catch (_) {}

    // Connectivity Stream
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (results) {
        _hasInternet = results.any(
          (r) => r != ConnectivityResult.none,
        );
        if (!_hasInternet) {
          _statusController.add(LocationServiceStatus.noInternet);
        }
      },
    );
  }

  void stop() {
    _isRunning = false;
    _positionSubscription?.cancel();
    _compassSubscription?.cancel();
    _connectivitySubscription?.cancel();
    _positionSubscription = null;
    _compassSubscription = null;
    _connectivitySubscription = null;
  }

  Future<LatLng?> getCurrentPosition() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<bool> isInternetAvailable() async {
    final result = await Connectivity().checkConnectivity();
    return result.any((r) => r != ConnectivityResult.none);
  }

  static double calculateDistance(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude, from.longitude,
      to.latitude, to.longitude,
    );
  }

  void dispose() {
    stop();
    _statusController.close();
    _positionController.close();
    _headingController.close();
  }
}
