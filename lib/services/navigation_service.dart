import 'dart:async';

import 'package:latlong2/latlong.dart';

import '../config/route_config.dart';
import 'live_location_service.dart';
import 'osrm_routing_service.dart';
import 'voice_navigation_service.dart';

/// State navigasi
enum NavigationState { idle, navigating, paused, arrived, offRoute }

/// Event navigasi yang bisa di-subscribe
enum NavigationEvent {
  stepChanged,
  recalculating,
  routeUpdated,
  arrived,
  offRoute,
  etaUpdated,
}

/// Service untuk mengelola turn-by-turn navigation
///
/// Integrasi antara:
/// - OSRM Routing
/// - Voice Navigation
/// - GPS Tracking
/// - Camera Control
class NavigationService {
  final OsrmRoutingService _routingService;
  final VoiceNavigationService _voiceService;
  final LiveLocationService _locationService;

  NavigationState _state = NavigationState.idle;
  RouteResult? _currentRoute;
  RouteResult? _alternativeRoute;
  int _currentStepIndex = 0;
  LatLng? _destination;
  String? _destinationName;
  Timer? _recalculationTimer;
  Timer? _proximityTimer;

  // Stream untuk update UI
  final _eventController = StreamController<NavigationEvent>.broadcast();
  Stream<NavigationEvent> get events => _eventController.stream;

  // Callbacks
  void Function(RouteResult route)? onRouteUpdated;
  void Function(int currentStep, List<NavigationStep> steps)? onStepChanged;
  void Function(String eta, String distance)? onEtaUpdated;
  void Function()? onArrived;
  void Function()? onRecalculating;
  void Function()? onOffRoute;
  void Function()? onFollowModeChanged;

  NavigationState get state => _state;
  RouteResult? get currentRoute => _currentRoute;
  RouteResult? get alternativeRoute => _alternativeRoute;
  int get currentStepIndex => _currentStepIndex;
  LatLng? get destination => _destination;
  String? get destinationName => _destinationName;

  /// Apakah dalam mode follow (camera mengikuti)
  bool _isFollowMode = false;
  bool get isFollowMode => _isFollowMode;

  NavigationService({
    required OsrmRoutingService routingService,
    required VoiceNavigationService voiceService,
    required LiveLocationService locationService,
  }) : _routingService = routingService,
       _voiceService = voiceService,
       _locationService = locationService;

  /// Mulai navigasi ke tujuan
  Future<void> startNavigation({
    required LatLng origin,
    required LatLng destination,
    String? destinationName,
    List<LatLng>? waypoints,
  }) async {
    if (_state == NavigationState.navigating) {
      await stopNavigation();
    }

    _destination = destination;
    _destinationName = destinationName;
    _currentStepIndex = 0;
    _state = NavigationState.navigating;
    _isFollowMode = true;

    // Reset voice cache untuk rute baru
    _voiceService.resetCache();

    // Hitung rute
    final route = await _routingService.getRoute(
      origin: origin,
      destination: destination,
      waypoints: waypoints,
      alternatives: true,
    );

    if (route == null) {
      _state = NavigationState.idle;
      throw Exception('Gagal menghitung rute');
    }

    _currentRoute = route;

    // Ambil alternatif jika ada
    if (route.alternatives != null && route.alternatives!.isNotEmpty) {
      _alternativeRoute = route.alternatives!.first;
    }

    // Notify route updated
    onRouteUpdated?.call(route);
    _eventController.add(NavigationEvent.routeUpdated);

    // Mulai proximity check
    _startProximityCheck();

    // Mulai route recalculation timer
    _startRecalculationTimer(origin);

    // Announce instruksi awal
    await _voiceService.announceAllSteps(
      route.steps
          .map(
            (s) => {
              'instruction': s.instruction,
              'distance': s.distance,
              'modifier': s.modifier ?? '',
            },
          )
          .toList(),
    );
  }

  /// Berhenti navigasi
  Future<void> stopNavigation() async {
    _state = NavigationState.idle;
    _currentRoute = null;
    _alternativeRoute = null;
    _currentStepIndex = 0;
    _isFollowMode = false;
    _destination = null;
    _destinationName = null;

    _recalculationTimer?.cancel();
    _proximityTimer?.cancel();
    await _voiceService.stop();
  }

  /// Pause navigasi
  void pauseNavigation() {
    if (_state == NavigationState.navigating) {
      _state = NavigationState.paused;
      _recalculationTimer?.cancel();
      _proximityTimer?.cancel();
    }
  }

  /// Resume navigasi
  Future<void> resumeNavigation() async {
    if (_state == NavigationState.paused) {
      _state = NavigationState.navigating;
      _startProximityCheck();
      _startRecalculationTimer(_locationService.lastPosition != null
          ? LatLng(
              _locationService.lastPosition!.latitude,
              _locationService.lastPosition!.longitude,
            )
          : null);
    }
  }

  /// Update posisi saat ini (panggil dari GPS stream)
  Future<void> updateCurrentPosition(LatLng position) async {
    if (_state != NavigationState.navigating) return;
    if (_currentRoute == null) return;

    // Cek apakah keluar rute
    if (OsrmRoutingService.isOffRoute(position, _currentRoute!.geometry)) {
      if (_state != NavigationState.offRoute) {
        _state = NavigationState.offRoute;
        _eventController.add(NavigationEvent.offRoute);
        onOffRoute?.call();

        // Recalculate
        await _recalculateRoute(position);
      }
    }
  }

  /// Toggle follow mode
  void toggleFollowMode() {
    _isFollowMode = !_isFollowMode;
    onFollowModeChanged?.call();
  }

  /// Aktifkan follow mode
  void enableFollowMode() {
    _isFollowMode = true;
    onFollowModeChanged?.call();
  }

  /// Nonaktifkan follow mode (saat user drag)
  void disableFollowMode() {
    _isFollowMode = false;
    onFollowModeChanged?.call();
  }

  // ===== PRIVATE METHODS =====

  /// Cek jarak ke setiap step, trigger voice jika mendekat
  void _startProximityCheck() {
    _proximityTimer?.cancel();

    // Check setiap 2 detik
    _proximityTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _checkStepProximity(),
    );
  }

  void _checkStepProximity() {
    if (_currentRoute == null) return;
    if (_locationService.lastPosition == null) return;

    final currentPos = LatLng(
      _locationService.lastPosition!.latitude,
      _locationService.lastPosition!.longitude,
    );

    final steps = _currentRoute!.steps;

    for (int i = _currentStepIndex; i < steps.length; i++) {
      final step = steps[i];
      final distance = OsrmRoutingService.distanceToPolyline(
        currentPos,
        _currentRoute!.geometry,
      );

      // Jika jarak < 100m dan masih belum diucapkan
      if (distance < 100 && i >= _currentStepIndex) {
        _voiceService.announceInstruction(
          instruction: step.instruction,
          distance: distance,
        );

        _currentStepIndex = i + 1;
        onStepChanged?.call(_currentStepIndex, steps);

        // Cek apakah sudah sampai di step terakhir
        if (_currentStepIndex >= steps.length) {
          _onArrived();
        }

        break;
      }
    }
  }

  void _startRecalculationTimer(LatLng? origin) {
    _recalculationTimer?.cancel();

    _recalculationTimer = Timer.periodic(
      Duration(seconds: RouteConfig.recalculateIntervalSeconds),
      (_) async {
        if (_state != NavigationState.navigating) return;
        if (origin == null || _destination == null) return;

        // Recalculate rute secara periodik untuk update ETA
        await _recalculateRoute(origin);
      },
    );
  }

  Future<void> _recalculateRoute(LatLng currentPosition) async {
    if (_destination == null) return;

    _eventController.add(NavigationEvent.recalculating);
    onRecalculating?.call();

    final newRoute = await _routingService.recalculateRoute(
      currentPosition: currentPosition,
      destination: _destination!,
    );

    if (newRoute != null) {
      _currentRoute = newRoute;
      _currentStepIndex = 0;

      _eventController.add(NavigationEvent.routeUpdated);
      onRouteUpdated?.call(newRoute);

      // Jika sedang off route, announce
      if (_state == NavigationState.offRoute) {
        _state = NavigationState.navigating;
        await _voiceService.announceOffRoute();
      }
    }
  }

  void _onArrived() {
    _state = NavigationState.arrived;
    _eventController.add(NavigationEvent.arrived);
    onArrived?.call();

    // Umumkan kedatangan
    if (_destinationName != null) {
      _voiceService.announceArrival(_destinationName!);
    } else {
      _voiceService.speakSimple('Anda telah sampai di tujuan');
    }

    _recalculationTimer?.cancel();
    _proximityTimer?.cancel();
  }

  // ===== PUBLIC API METHODS =====

  /// Dapatkan step saat ini
  NavigationStep? getCurrentStep([LatLng? currentPosition]) {
    if (_currentRoute == null || _currentRoute!.steps.isEmpty) return null;
    if (_currentStepIndex >= _currentRoute!.steps.length) return null;
    return _currentRoute!.steps[_currentStepIndex];
  }

  /// Set route manual (tanpa startNavigation)
  void setRoute({
    required List<LatLng> geometry,
    required List<dynamic> legs,
    required double totalDistance,
    required double totalDuration,
  }) {
    final steps = <NavigationStep>[];
    for (final leg in legs) {
      final legMap = leg as Map<String, dynamic>;
      final legSteps = legMap['steps'] as List<dynamic>? ?? [];
      for (final s in legSteps) {
        final step = s as Map<String, dynamic>;
        final maneuver = step['maneuver'] as Map<String, dynamic>? ?? {};
        steps.add(NavigationStep(
          instruction: step['name'] as String? ?? '',
          distance: (step['distance'] as num?)?.toDouble() ?? 0,
          duration: (step['duration'] as num?)?.toDouble() ?? 0,
          streetName: step['name'] as String?,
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
    _currentRoute = RouteResult(
      geometry: geometry,
      distance: totalDistance,
      duration: totalDuration,
      steps: steps,
    );
  }

  /// Info step saat ini untuk UI
  Map<String, dynamic>? getCurrentStepInfo(LatLng? currentPosition) {
    if (_currentRoute == null || _currentRoute!.steps.isEmpty) return null;
    int idx = _currentStepIndex;
    String street = '';
    String nextInst = '';
    double nextDist = 0;
    if (idx < _currentRoute!.steps.length) {
      final step = _currentRoute!.steps[idx];
      street = step.streetName ?? '';
      nextInst = step.instruction;
      nextDist = step.distance;
    }
    double remainingDist = _currentRoute!.distance;
    if (_currentRoute!.steps.length > 0) {
      remainingDist = _currentRoute!.distance * (1 - (idx / _currentRoute!.steps.length).clamp(0.0, 1.0));
    }
    int remainingDur = _currentRoute!.duration.round();
    if (_currentRoute!.steps.length > 0) {
      remainingDur = (_currentRoute!.duration * (1 - (idx / _currentRoute!.steps.length).clamp(0.0, 1.0))).round();
    }
    return {
      'currentStepIndex': idx,
      'currentStreet': street,
      'nextInstruction': nextInst,
      'nextInstructionDistance': nextDist,
      'remainingDistance': remainingDist,
      'remainingDuration': remainingDur,
    };
  }

  /// Dispose semua resource
  void dispose() {
    _recalculationTimer?.cancel();
    _proximityTimer?.cancel();
    _eventController.close();
  }
}
