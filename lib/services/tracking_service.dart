import 'dart:async';
import 'package:latlong2/latlong.dart';
import 'live_location_service.dart';

class TrackingService {
  Timer? _interpolationTimer;
  Timer? _predictionTimer;

  LatLng? _lastPosition;
  LatLng? _targetPosition;
  double _lastHeading = 0;
  double _targetHeading = 0;
  double _lastSpeed = 0;

  final List<LatLng> _positionHistory = [];
  static const int maxHistoryLength = 500;

  void Function(LatLng position, double heading, double speed)? onPositionInterpolated;
  void Function(LatLng predictedPosition)? onPredictedPosition;

  TrackingService();

  LatLng? get currentInterpolatedPosition => _lastPosition;
  double get currentHeading => _lastHeading;
  double get currentSpeed => _lastSpeed;
  List<LatLng> get positionHistory => List.unmodifiable(_positionHistory);

  void startTracking({
    required void Function(LatLng position, double heading, double speed) onUpdate,
  }) {
    onPositionInterpolated = onUpdate;
    _interpolationTimer = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => _interpolatePosition(),
    );
    _predictionTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _predictPosition(),
    );
  }

  void stopTracking() {
    _interpolationTimer?.cancel();
    _predictionTimer?.cancel();
    _positionHistory.clear();
  }

  void updateRawPosition(LatLng position, {double? heading, double? speed}) {
    _targetPosition = position;
    if (heading != null) _targetHeading = heading;
    if (speed != null) _lastSpeed = speed;
    _positionHistory.add(position);
    if (_positionHistory.length > maxHistoryLength) _positionHistory.removeAt(0);
    if (_lastPosition == null) {
      _lastPosition = position;
      if (heading != null) _lastHeading = heading;
      onPositionInterpolated?.call(position, _lastHeading, _lastSpeed);
    }
  }

  void updateHeading(double heading) {
    if (heading < 0) heading += 360;
    _targetHeading = heading;
  }

  double calculateDistanceTo(LatLng target) {
    if (_lastPosition == null) return double.infinity;
    return LiveLocationService.calculateDistance(
      lat1: _lastPosition!.latitude,
      lon1: _lastPosition!.longitude,
      lat2: target.latitude,
      lon2: target.longitude,
    );
  }

  void clearHistory() {
    _positionHistory.clear();
  }

  void _interpolatePosition() {
    if (_lastPosition == null || _targetPosition == null) return;
    final t = 0.15;
    final newLat = _lastPosition!.latitude +
        (_targetPosition!.latitude - _lastPosition!.latitude) * t;
    final newLng = _lastPosition!.longitude +
        (_targetPosition!.longitude - _lastPosition!.longitude) * t;
    _lastPosition = LatLng(newLat, newLng);
    double headingDiff = _targetHeading - _lastHeading;
    if (headingDiff > 180) headingDiff -= 360;
    if (headingDiff < -180) headingDiff += 360;
    _lastHeading += headingDiff * 0.3;
    if (_lastHeading < 0) _lastHeading += 360;
    if (_lastHeading >= 360) _lastHeading -= 360;
    onPositionInterpolated?.call(_lastPosition!, _lastHeading, _lastSpeed);
  }

  void _predictPosition() {
    if (_lastPosition == null || _lastSpeed < 1) return;
    final distancePerSecond = _lastSpeed * 1000 / 3600;
    final headingRad = _lastHeading * 3.14159 / 180;
    final predictedLat = _lastPosition!.latitude +
        (distancePerSecond * headingRad).clamp(-0.001, 0.001);
    final predictedLng = _lastPosition!.longitude +
        (distancePerSecond * headingRad).clamp(-0.001, 0.001);
    onPredictedPosition?.call(LatLng(predictedLat, predictedLng));
  }

  void dispose() {
    stopTracking();
  }
}
