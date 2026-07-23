import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class AnimatedMarker {
  final String id;
  LatLng currentPosition;
  LatLng targetPosition;
  double currentHeading;
  double targetHeading;
  final Widget Function(bool isSelected) builder;
  bool isSelected;
  final AnimationController? animationController;

  AnimatedMarker({
    required this.id,
    required this.currentPosition,
    required this.targetPosition,
    this.currentHeading = 0,
    this.targetHeading = 0,
    required this.builder,
    this.isSelected = false,
    this.animationController,
  });
}

class MarkerManager {
  final Map<String, AnimatedMarker> _markers = {};
  Timer? _animationTimer;
  String? _selectedMarkerId;

  void Function(AnimatedMarker marker)? onMarkerSelected;
  void Function(String id, LatLng position, double heading)? onMarkerMoved;

  Map<String, AnimatedMarker> get markers => Map.unmodifiable(_markers);
  String? get selectedMarkerId => _selectedMarkerId;

  void addMarker(AnimatedMarker marker) {
    _markers[marker.id] = marker;
  }

  void updateMarkerPosition(String id, LatLng position, {double? heading}) {
    final marker = _markers[id];
    if (marker != null) {
      marker.targetPosition = position;
      if (heading != null) marker.targetHeading = heading;
    }
  }

  void removeMarker(String id) {
    _markers.remove(id);
    if (_selectedMarkerId == id) {
      _selectedMarkerId = null;
    }
  }

  void selectMarker(String? id) {
    _selectedMarkerId = id;
    for (final marker in _markers.values) {
      marker.isSelected = marker.id == id;
    }
    if (id != null && _markers.containsKey(id)) {
      onMarkerSelected?.call(_markers[id]!);
    }
  }

  void clearAll() {
    _markers.clear();
    _selectedMarkerId = null;
  }

  void startAnimation() {
    _animationTimer?.cancel();
    _animationTimer = Timer.periodic(
      const Duration(milliseconds: 50),
      (_) => _animateMarkers(),
    );
  }

  void stopAnimation() {
    _animationTimer?.cancel();
  }

  void _animateMarkers() {
    for (final marker in _markers.values) {
      final dx = marker.targetPosition.latitude - marker.currentPosition.latitude;
      final dy = marker.targetPosition.longitude - marker.currentPosition.longitude;
      final distance = (dx * dx + dy * dy);

      if (distance > 0.0000001) {
        final newLat = marker.currentPosition.latitude + dx * 0.2;
        final newLng = marker.currentPosition.longitude + dy * 0.2;
        marker.currentPosition = LatLng(newLat, newLng);
      } else {
        marker.currentPosition = marker.targetPosition;
      }

      double headingDiff = marker.targetHeading - marker.currentHeading;
      if (headingDiff > 180) headingDiff -= 360;
      if (headingDiff < -180) headingDiff += 360;
      marker.currentHeading += headingDiff * 0.2;
      if (marker.currentHeading < 0) marker.currentHeading += 360;
      if (marker.currentHeading >= 360) marker.currentHeading -= 360;

      onMarkerMoved?.call(
        marker.id,
        marker.currentPosition,
        marker.currentHeading,
      );
    }
  }

  void dispose() {
    stopAnimation();
    _markers.clear();
  }
}
