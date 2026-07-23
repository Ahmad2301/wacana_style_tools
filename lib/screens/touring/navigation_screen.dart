import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../config/map_config.dart';
import '../../services/osrm_routing_service.dart';
import '../../services/voice_navigation_service.dart';
import '../../services/location_service.dart';
import '../../managers/camera_manager.dart';
import '../../widgets/touring/navigation_top_card.dart';
import '../../widgets/touring/navigation_bottom_panel.dart';
import '../../widgets/touring/compass_widget.dart';
import '../../widgets/touring/scale_widget.dart';

class NavigationScreen extends ConsumerStatefulWidget {
  final LatLng destination;
  final String destinationName;
  final String? destinationAddress;
  final LatLng? meetingPoint;

  const NavigationScreen({
    super.key,
    required this.destination,
    required this.destinationName,
    this.destinationAddress,
    this.meetingPoint,
  });

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen> {
  final MapController _mapController = MapController();
  late CameraManager _cameraManager;
  final OsrmRoutingService _routingService = OsrmRoutingService();
  final VoiceNavigationService _voiceService = VoiceNavigationService();
  final LocationService _locationService = LocationService();
  StreamSubscription? _positionSub;

  LatLng? _currentPosition;
  double _currentHeading = 0;
  double _currentSpeed = 0;

  bool _isLoadingRoute = false;
  bool _isNavigating = false;
  bool _showTopCard = true;

  // Route data
  List<LatLng> _mainRoute = [];
  List<List<LatLng>> _alternativeRoutes = [];
  double _totalDistance = 0;
  double _totalDuration = 0;

  // Navigation state
  String _currentStreet = '';
  String _nextInstruction = '';
  double _nextInstructionDistance = 0;

  @override
  void initState() {
    super.initState();
    _cameraManager = CameraManager(_mapController);
    _initNavigation();
  }

  Future<void> _initNavigation() async {
    await _locationService.start();
    _positionSub = _locationService.positionStream.listen(
      (pos) {
        setState(() {
          _currentPosition = pos;
          _currentSpeed = _locationService.lastSpeed;
          _currentHeading = _locationService.lastHeading;
        });
        if (_isNavigating) {
          _cameraManager.followPosition(
            pos,
            heading: _currentHeading,
            speed: _currentSpeed,
          );
          _updateNavigation();
        }
      },
    );
    _calculateRoute();
  }

  Future<void> _calculateRoute() async {
    setState(() => _isLoadingRoute = true);
    try {
      final origin = await _locationService.getCurrentPosition();
      if (origin == null) return;

      final result = await _routingService.getRoute(
        origin: origin,
        destination: widget.destination,
        alternatives: true,
      );

      if (result != null) {
        setState(() {
          _mainRoute = result.geometry;
          _alternativeRoutes =
              result.alternatives?.map((a) => a.geometry).toList() ?? [];
          _totalDistance = result.distance;
          _totalDuration = result.duration;
          _isLoadingRoute = false;
        });
      }
    } catch (_) {
      setState(() => _isLoadingRoute = false);
    }
  }

  void _updateNavigation() {
    if (_totalDuration > 0) {
      setState(() {
        _totalDuration -= 1;
        if (_totalDuration < 0) _totalDuration = 0;
      });
    }
    if (_totalDistance > 0) {
      final decrement = _currentSpeed > 0 ? _currentSpeed / 3.6 : 5;
      setState(() {
        _totalDistance -= decrement;
        if (_totalDistance < 0) _totalDistance = 0;
      });
    }
  }

  void _startNavigation() {
    setState(() => _isNavigating = true);
    _cameraManager.setFollowMode(FollowMode.followWithHeading);
    _voiceService.speakSimple('Menuju ${widget.destinationName}');
  }

  void _cancelNavigation() {
    setState(() {
      _isNavigating = false;
    });
    _cameraManager.setFollowMode(FollowMode.off);
    _voiceService.stop();
    Navigator.pop(context);
  }

  void _onMapTapped() {
    setState(() => _showTopCard = !_showTopCard);
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _routingService.dispose();
    _voiceService.dispose();
    _locationService.dispose();
    _cameraManager.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomPanelHeight = screenHeight * 0.28;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // --- MAP ---
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter:
                    _currentPosition ?? const LatLng(-6.2088, 106.8456),
                initialZoom: MapConfig.followZoom,
                onTap: (_, __) => _onMapTapped(),
                onMapEvent: (event) {
                  if (event is MapEventMoveEnd && _isNavigating) {
                    setState(() => _isNavigating = false);
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: MapConfig.streets,
                  userAgentPackageName: MapConfig.userAgentPackageName,
                ),
                // Polyline routes
                if (_mainRoute.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _mainRoute,
                        color: const Color(0xFF4285F4),
                        strokeWidth: 6,
                      ),
                      ..._alternativeRoutes.map(
                        (alt) => Polyline(
                          points: alt,
                          color: Colors.grey.withOpacity(0.5),
                          strokeWidth: 3,
                        ),
                      ),
                    ],
                  ),
                // Markers
                MarkerLayer(
                  markers: [
                    if (_currentPosition != null)
                      Marker(
                        point: _currentPosition!,
                        width: 24,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF4285F4),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Center(
                            child: Icon(Icons.navigation_rounded,
                                color: Colors.white, size: 14),
                          ),
                        ),
                      ),
                    if (widget.meetingPoint != null)
                      Marker(
                        point: widget.meetingPoint!,
                        width: 30,
                        height: 40,
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.flag_rounded,
                                color: Colors.green, size: 30),
                          ],
                        ),
                      ),
                    Marker(
                      point: widget.destination,
                      width: 40,
                      height: 50,
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_on_rounded,
                              color: Color(0xFFE53935), size: 36),
                          Text('Tujuan',
                              style: TextStyle(
                                  fontSize: 9, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Loading overlay
            if (_isLoadingRoute)
              Positioned.fill(
                child: Container(
                  color: Colors.black26,
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),

            // Top card
            if (_showTopCard)
              Positioned(
                top: 8,
                left: 12,
                right: 12,
                child: NavigationTopCard(
                  destinationName: widget.destinationName,
                  etaMinutes: (_totalDuration / 60).round(),
                  distanceMeters: _totalDistance,
                  speedKmh: _currentSpeed,
                  currentStreet: _currentStreet,
                  nextInstruction: _nextInstruction,
                  nextInstructionDistance: _nextInstructionDistance,
                ),
              ),

            // Compass
            Positioned(
              top: _showTopCard ? 100 : 16,
              right: 12,
              child: CompassWidget(
                heading: _currentHeading,
                onTap: () => _cameraManager.reCenter(),
              ),
            ),

            // Scale
            Positioned(
              left: 12,
              bottom: bottomPanelHeight + 16,
              child: ScaleWidget(
                metersPerPixel:
                    156543.0 / (1 << _mapController.camera.zoom.toInt()),
              ),
            ),

            // Bottom panel
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: bottomPanelHeight,
              child: NavigationBottomPanel(
                destinationName: widget.destinationName,
                destinationAddress: widget.destinationAddress ?? '',
                etaMinutes: (_totalDuration / 60).round(),
                distanceMeters: _totalDistance,
                isNavigating: _isNavigating,
                onStartNavigation: _startNavigation,
                onShareLocation: () {},
                onCancelNavigation: _cancelNavigation,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
