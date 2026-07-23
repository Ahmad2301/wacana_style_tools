import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

enum FollowMode { off, follow, followWithHeading }

class CameraManager {
  final MapController _mapController;
  FollowMode _mode = FollowMode.off;
  LatLng? _targetPosition;
  double _targetZoom = 15.0;

  bool get isFollowing => _mode != FollowMode.off;
  FollowMode get mode => _mode;

  VoidCallback? onFollowModeChanged;

  CameraManager(this._mapController);

  void setFollowMode(FollowMode mode) {
    _mode = mode;
    onFollowModeChanged?.call();
  }

  void followPosition(LatLng position, {double? heading, double? speed}) {
    if (_mode == FollowMode.off) return;
    _targetPosition = position;
    double zoom = _targetZoom;
    if (speed != null) {
      if (speed > 60) {
        zoom = 13.0;
      } else if (speed > 30) {
        zoom = 14.5;
      } else {
        zoom = 16.0;
      }
    }
    _mapController.move(position, zoom);
  }

  void reCenter() {
    if (_targetPosition != null) {
      _mode = FollowMode.follow;
      _mapController.move(_targetPosition!, _targetZoom);
      onFollowModeChanged?.call();
    }
  }

  void onUserInteracted() {
    if (_mode != FollowMode.off) {
      _mode = FollowMode.off;
      onFollowModeChanged?.call();
    }
  }

  void moveTo(LatLng position, {double zoom = 15.0}) {
    _targetPosition = position;
    _targetZoom = zoom;
    _mapController.move(position, zoom);
  }

  void zoomIn() {
    final z = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, (z + 1).clamp(3.0, 19.0));
  }

  void zoomOut() {
    final z = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, (z - 1).clamp(3.0, 19.0));
  }

  void dispose() {
    _mode = FollowMode.off;
    _targetPosition = null;
  }
}
