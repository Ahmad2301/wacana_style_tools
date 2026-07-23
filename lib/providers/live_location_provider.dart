import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/firestore_fields.dart';
import '../services/firestore_service.dart';
import '../services/live_location_service.dart';
import 'providers.dart';

// ===== PROVIDER UNTUK LIVE LOCATION SERVICE =====

final liveLocationServiceProvider = Provider<LiveLocationService>((ref) {
  final service = LiveLocationService();
  ref.onDispose(() => service.dispose());
  return service;
});

// ===== NOTIFIER UNTUK TOURING ID SAAT INI =====

class CurrentTouringIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setTouringId(String? id) => state = id;
}

final currentTouringIdProvider =
    NotifierProvider<CurrentTouringIdNotifier, String?>(
      CurrentTouringIdNotifier.new,
    );

// ===== PROVIDER UNTUK STREAM LOKASI ANGGOTA =====

final memberLocationsProvider = StreamProvider.family
    .autoDispose<List<Map<String, dynamic>>, String>((ref, touringId) {
      final firestore = ref.read(firestoreServiceProvider);
      final stream = firestore.memberLocationStream(touringId);

      return stream.map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data[FirestoreFields.uid] = doc.id;
          return data;
        }).toList();
      });
    });

// ===== PROVIDER UNTUK STREAM DOKUMEN TOURING =====

final touringDocStreamProvider = StreamProvider.family
    .autoDispose<Map<String, dynamic>?, String>((ref, touringId) {
      final firestore = ref.read(firestoreServiceProvider);
      return firestore.touringDocStream(touringId).map((snapshot) {
        if (!snapshot.exists) return null;
        return snapshot.data();
      });
    });

// ===== PROVIDER UNTUK DATA USER LAIN =====

final memberUserDataProvider = FutureProvider.family
    .autoDispose<Map<String, dynamic>?, String>((ref, uid) async {
      final firestore = ref.read(firestoreServiceProvider);
      return await firestore.getUserDocOnce(uid: uid);
    });

// ===== NOTIFIER UNTUK UPDATE LOKASI =====

class LocationUpdateNotifier extends Notifier<bool> {
  LiveLocationService? _locationService;
  FirestoreService? _firestoreService;
  StreamSubscription? _subscription;

  String? _currentTouringId;
  String? _currentUid;
  DateTime? _lastHistorySave;
  int _stoppedSeconds = 0;
  DateTime? _lastMovementTime;

  @override
  bool build() {
    _locationService = ref.read(liveLocationServiceProvider);
    _firestoreService = ref.read(firestoreServiceProvider);
    ref.onDispose(() => stopLocationUpdates());
    return false;
  }

  void startLocationUpdates({required String touringId, required String uid}) {
    if (state) return;

    _currentTouringId = touringId;
    _currentUid = uid;
    _lastHistorySave = DateTime.now();

    _subscription = _locationService!.startListening(
      onLocationUpdate: (position) {
        final speedKmh = LiveLocationService.speedToKmh(position.speed);
        _updateLocation(
          latitude: position.latitude,
          longitude: position.longitude,
          speed: speedKmh,
          heading: position.heading,
        );

        // Track stopped time
        if (position.speed < 0.5) {
          // Speed < 0.5 m/s (~1.8 km/h) = stopped
          if (_lastMovementTime != null) {
            _stoppedSeconds = DateTime.now()
                .difference(_lastMovementTime!)
                .inSeconds;
          }
        } else {
          _lastMovementTime = DateTime.now();
          _stoppedSeconds = 0;
        }

        // Save location history every 5 minutes
        final now = DateTime.now();
        if (_lastHistorySave != null &&
            now.difference(_lastHistorySave!).inMinutes >= 5) {
          _lastHistorySave = now;
          _firestoreService?.saveLocationHistory(
            touringId: _currentTouringId!,
            uid: _currentUid!,
            latitude: position.latitude,
            longitude: position.longitude,
            speed: speedKmh,
            heading: position.heading,
          );
        }
      },
    );

    state = true;
  }

  Future<void> _updateLocation({
    required double latitude,
    required double longitude,
    double? speed,
    double? heading,
  }) async {
    if (_currentTouringId == null || _currentUid == null) return;

    try {
      await _firestoreService!.updateMemberLocation(
        touringId: _currentTouringId!,
        uid: _currentUid!,
        latitude: latitude,
        longitude: longitude,
        memberStatus: FirestoreFields.memberStatusActive,
        speed: speed,
        heading: heading,
        stoppedDuration: _stoppedSeconds > 0 ? _stoppedSeconds : null,
        isOffRoute: null, // Future: implement route checking
      );
    } catch (_) {}
  }

  Future<void> updateMemberStatus(String status) async {
    if (_currentTouringId == null || _currentUid == null) return;
    if (_locationService!.lastPosition == null) return;

    try {
      final speedKmh = LiveLocationService.speedToKmh(
        _locationService!.lastPosition!.speed,
      );
      await _firestoreService!.updateMemberLocation(
        touringId: _currentTouringId!,
        uid: _currentUid!,
        latitude: _locationService!.lastPosition!.latitude,
        longitude: _locationService!.lastPosition!.longitude,
        memberStatus: status,
        speed: speedKmh,
        heading: _locationService!.lastPosition!.heading,
      );
    } catch (_) {}
  }

  void stopLocationUpdates() {
    _subscription?.cancel();
    _subscription = null;
    _locationService?.stopListening();
    _currentTouringId = null;
    _currentUid = null;
    _stoppedSeconds = 0;
    _lastMovementTime = null;
    state = false;
  }

  int get stoppedSeconds => _stoppedSeconds;
  String? get currentTouringId => _currentTouringId;
  String? get currentUid => _currentUid;
}

final locationUpdateNotifierProvider =
    NotifierProvider<LocationUpdateNotifier, bool>(LocationUpdateNotifier.new);

// ===== PROVIDER UNTUK PUBLIC TOURINGS =====

final publicTouringsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final firestore = ref.read(firestoreServiceProvider);
      return await firestore.getPublicTourings();
    });
