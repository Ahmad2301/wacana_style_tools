import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../config/firestore_fields.dart';
import '../../config/map_config.dart';
import '../../models/checkpoint.dart';
import '../../providers/checkpoint_provider.dart';
import '../../providers/live_location_provider.dart';
import '../../providers/providers.dart';
import '../../providers/touring_room_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/live_location_service.dart';
import '../../widgets/touring/member_marker.dart';
import '../../widgets/touring/member_bottom_sheet.dart';
import '../../widgets/touring/sheet/draggable_touring_sheet.dart';
import '../../widgets/touring/map/map_controls.dart';
import '../../widgets/touring/dialogs/invite_menu_sheet.dart';
import '../../widgets/touring/dialogs/checkpoint_sheet.dart';
import '../../widgets/touring/room_info_sheet.dart';
import '../../widgets/touring/convoy_overview_sheet.dart';

class TouringRoomScreen extends ConsumerStatefulWidget {
  final String touringId;

  const TouringRoomScreen({super.key, required this.touringId});

  @override
  ConsumerState<TouringRoomScreen> createState() => _TouringRoomScreenState();
}

class _TouringRoomScreenState extends ConsumerState<TouringRoomScreen> {
  final MapController _mapController = MapController();
  LatLng? _currentPosition;
  bool _isLiveActive = false;
  int _currentMapLayer = 0;

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    _startLiveLocation();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _stopLiveLocation();
    super.dispose();
  }

  void _startLiveLocation() {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    final locationNotifier = ref.read(locationUpdateNotifierProvider.notifier);
    locationNotifier.startLocationUpdates(
      touringId: widget.touringId,
      uid: uid,
    );

    setState(() => _isLiveActive = true);

    final firestore = ref.read(firestoreServiceProvider);
    firestore.updateTouring(
      touringId: widget.touringId,
      data: {
        FirestoreFields.isLiveActive: true,
        FirestoreFields.status: FirestoreFields.statusOngoing,
      },
    );
  }

  void _stopLiveLocation() {
    final locationNotifier = ref.read(locationUpdateNotifierProvider.notifier);
    locationNotifier.stopLocationUpdates();
    setState(() => _isLiveActive = false);

    final uid = ref.read(currentUidProvider);
    if (uid != null) {
      locationNotifier.updateMemberStatus(FirestoreFields.memberStatusOffline);
    }
  }

  void _centerToMember(double lat, double lng) {
    _mapController.move(LatLng(lat, lng), 15.0);
  }

  void _centerToMyLocation() {
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, 15.0);
    }
  }

  void _centerToLeader(List<Map<String, dynamic>> members) {
    final leader = members.cast<Map<String, dynamic>?>().firstWhere(
      (m) => m?[FirestoreFields.role] == 'leader',
      orElse: () => null,
    );
    if (leader != null) {
      final lat = (leader[FirestoreFields.latitude] as num?)?.toDouble();
      final lng = (leader[FirestoreFields.longitude] as num?)?.toDouble();
      if (lat != null && lng != null) {
        _centerToMember(lat, lng);
      }
    }
  }

  void _fitAllMembers(List<Map<String, dynamic>> members) {
    final positions = members
        .where(
          (m) =>
              m[FirestoreFields.latitude] != null &&
              m[FirestoreFields.longitude] != null &&
              m[FirestoreFields.memberStatus] !=
                  FirestoreFields.memberStatusLeft &&
              m[FirestoreFields.memberStatus] !=
                  FirestoreFields.memberStatusOffline,
        )
        .map(
          (m) => LatLng(
            (m[FirestoreFields.latitude] as num).toDouble(),
            (m[FirestoreFields.longitude] as num).toDouble(),
          ),
        )
        .toList();

    if (positions.isEmpty) return;
    if (positions.length == 1) {
      _mapController.move(positions.first, 15.0);
      return;
    }

    double minLat = positions.first.latitude;
    double maxLat = positions.first.latitude;
    double minLng = positions.first.longitude;
    double maxLng = positions.first.longitude;

    for (final pos in positions) {
      if (pos.latitude < minLat) minLat = pos.latitude;
      if (pos.latitude > maxLat) maxLat = pos.latitude;
      if (pos.longitude < minLng) minLng = pos.longitude;
      if (pos.longitude > maxLng) maxLng = pos.longitude;
    }

    final center = LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);
    _mapController.move(center, 12.0);
  }

  void _zoomIn() {
    final zoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, zoom + 1);
  }

  void _zoomOut() {
    final zoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, zoom - 1);
  }

  void _changeLayer() {
    final nextIndex = (_currentMapLayer + 1) % MapConfig.layers.length;
    setState(() => _currentMapLayer = nextIndex);
  }

  void _navigateToDestination() {
    final touringData = ref.read(touringDocStreamProvider(widget.touringId));
    touringData.whenData((data) {
      if (data == null) return;
      final destGeo = data[FirestoreFields.destinationGeo] as dynamic;
      if (destGeo != null) {
        _mapController.move(LatLng(destGeo.latitude, destGeo.longitude), 14.0);
      }
    });
  }

  void _showInviteMenu() {
    final touringData = ref.read(touringDocStreamProvider(widget.touringId));
    touringData.whenData((data) {
      if (data == null) return;
      final inviteCode = (data[FirestoreFields.inviteCode] ?? '').toString();
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => InviteMenuSheet(
          inviteCode: inviteCode,
          touringId: widget.touringId,
        ),
      );
    });
  }

  void _showCreateCheckpoint() {
    if (_currentPosition == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CheckpointSheet(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
      ),
    ).then((result) {
      if (result != null && mounted) {
        final data = result as Map<String, dynamic>;
        final uid = ref.read(currentUidProvider);
        if (uid == null) return;

        ref
            .read(checkpointServiceProvider)
            .createCheckpoint(
              touringId: widget.touringId,
              name: data['name'] as String,
              type: data['type'] as String,
              latitude: data['latitude'] as double,
              longitude: data['longitude'] as double,
              createdBy: uid,
            );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Checkpoint berhasil dibuat'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _showMemberDetail(Map<String, dynamic> member) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MemberBottomSheet(
        memberData: member,
        currentUid: ref.read(currentUidProvider) ?? '',
        touringId: widget.touringId,
        currentLat: _currentPosition?.latitude,
        currentLng: _currentPosition?.longitude,
        onCenterMap: () {
          Navigator.pop(context);
          final lat = (member[FirestoreFields.latitude] as num).toDouble();
          final lng = (member[FirestoreFields.longitude] as num).toDouble();
          _centerToMember(lat, lng);
        },
      ),
    );
  }

  void _showConvoyOverview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ConvoyOverviewSheet(
        touringId: widget.touringId,
        currentLat: _currentPosition?.latitude,
        currentLng: _currentPosition?.longitude,
      ),
    );
  }

  void _showRoomInfo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RoomInfoSheet(touringId: widget.touringId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final touringAsync = ref.watch(touringDocStreamProvider(widget.touringId));
    final memberLocations = ref.watch(
      memberLocationsProvider(widget.touringId),
    );
    final checkpointsAsync = ref.watch(
      checkpointsStreamProvider(widget.touringId),
    );
    final uid = ref.read(currentUidProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF212121),
      body: SafeArea(
        child: Stack(
          children: [
            // ===== MAP (60% area) =====
            _buildMap(memberLocations, checkpointsAsync, uid),

            // ===== TOP INFO OVERLAY =====
            _buildTopOverlay(touringAsync, memberLocations),

            // ===== MAP CONTROLS (right) =====
            _buildMapControls(),

            // ===== DRAGGABLE BOTTOM SHEET (40%) =====
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: MediaQuery.of(context).size.height * 0.42,
              child: DraggableTouringSheet(
                touringId: widget.touringId,
                onMemberTap: _centerToMember,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap(
    AsyncValue<List<Map<String, dynamic>>> memberLocations,
    AsyncValue<List<Checkpoint>> checkpointsAsync,
    String? uid,
  ) {
    // Dapatkan meeting point & destination geo untuk polyline
    LatLng? meetingPoint;
    LatLng? destination;
    final touringData = ref.watch(touringDocStreamProvider(widget.touringId));
    touringData.whenData((data) {
      if (data == null) return;
      final mpGeo = data[FirestoreFields.meetingPointGeo] as dynamic;
      if (mpGeo != null) {
        meetingPoint = LatLng(mpGeo.latitude, mpGeo.longitude);
      }
      final destGeo = data[FirestoreFields.destinationGeo] as dynamic;
      if (destGeo != null) {
        destination = LatLng(destGeo.latitude, destGeo.longitude);
      }
    });

    final currentLayer = MapConfig.layers[_currentMapLayer];

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: const LatLng(-6.2088, 106.8456),
        initialZoom: 12.0,
        onTap: (_, __) {
          ref.read(touringRoomStateProvider.notifier).toggleInfoOverlay();
        },
      ),
      children: [
        // MapTiler TileLayer - menggunakan style dari MapConfig
        TileLayer(
          urlTemplate: currentLayer.url,
          userAgentPackageName: MapConfig.userAgentPackageName,
        ),

        // Route Polyline
        if (meetingPoint != null && destination != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: [meetingPoint!, destination!],
                color: _primaryRed.withOpacity(0.6),
                strokeWidth: 3,
              ),
            ],
          ),

        // Checkpoint Markers
        checkpointsAsync.when(
          data: (checkpoints) {
            return MarkerLayer(
              markers: checkpoints.map((cp) {
                return Marker(
                  point: LatLng(cp.latitude, cp.longitude),
                  width: 40,
                  height: 50,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: Center(
                          child: Text(
                            cp.icon,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                        child: Text(
                          cp.label,
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),

        // Member Markers (Life360 style)
        memberLocations.when(
          data: (members) {
            return MarkerLayer(
              markers: members
                  .where(
                    (m) =>
                        m[FirestoreFields.latitude] != null &&
                        m[FirestoreFields.longitude] != null &&
                        m[FirestoreFields.memberStatus] !=
                            FirestoreFields.memberStatusLeft,
                  )
                  .map((member) {
                    final isSelf = member[FirestoreFields.uid] == uid;
                    final lat = (member[FirestoreFields.latitude] as num)
                        .toDouble();
                    final lng = (member[FirestoreFields.longitude] as num)
                        .toDouble();

                    if (isSelf) {
                      _currentPosition = LatLng(lat, lng);
                    }

                    return Marker(
                      point: LatLng(lat, lng),
                      width: 70,
                      height: 80,
                      child: MemberMarker(
                        memberData: member,
                        isSelf: isSelf,
                        onTap: () => _showMemberDetail(member),
                      ),
                    );
                  })
                  .toList(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),

        // Meeting Point Marker
        if (meetingPoint != null)
          MarkerLayer(
            markers: [
              Marker(
                point: meetingPoint!,
                width: 40,
                height: 50,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.flag_rounded, color: Colors.green, size: 32),
                    Text(
                      'Start',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

        // Destination Marker
        if (destination != null)
          MarkerLayer(
            markers: [
              Marker(
                point: destination!,
                width: 40,
                height: 50,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flag_rounded,
                      color: Color(0xFFE53935),
                      size: 32,
                    ),
                    Text(
                      'Finish',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildTopOverlay(
    AsyncValue<Map<String, dynamic>?> touringAsync,
    AsyncValue<List<Map<String, dynamic>>> memberLocations,
  ) {
    final roomState = ref.watch(touringRoomStateProvider);

    if (!roomState.showInfoOverlay) return const SizedBox.shrink();

    return Positioned(
      top: 8,
      left: 12,
      right: 12,
      child: AnimatedOpacity(
        opacity: roomState.showInfoOverlay ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: touringAsync.when(
          data: (data) {
            if (data == null) return const SizedBox.shrink();

            final title = (data[FirestoreFields.title] ?? '').toString();
            final meetingPoint = (data[FirestoreFields.meetingPoint] ?? '')
                .toString();
            final destination = (data[FirestoreFields.destination] ?? '')
                .toString();
            final ownerUid = (data[FirestoreFields.ownerUid] ?? '').toString();
            final uid = ref.read(currentUidProvider);
            final isLeader = ownerUid == uid;

            int memberCount = 0;
            memberLocations.whenData((members) {
              memberCount = members
                  .where(
                    (m) =>
                        m[FirestoreFields.memberStatus] !=
                        FirestoreFields.memberStatusLeft,
                  )
                  .length;
            });

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _primaryRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.route_rounded,
                          color: _primaryRed,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 1),
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  'LIVE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$memberCount anggota',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: _textLight,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (isLeader)
                        InkWell(
                          onTap: _showCreateCheckpoint,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.flag_rounded,
                              color: Colors.orange,
                              size: 18,
                            ),
                          ),
                        ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: _showInviteMenu,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.person_add_alt_1_rounded,
                            color: Colors.blue,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: _showRoomInfo,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _primaryRed.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.settings_rounded,
                            color: _primaryRed,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 12,
                        color: _primaryRed,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          meetingPoint,
                          style: const TextStyle(
                            fontSize: 10,
                            color: _textLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 10,
                        color: _textLight,
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.flag_rounded,
                        size: 12,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          destination,
                          style: const TextStyle(
                            fontSize: 10,
                            color: _textLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildMapControls() {
    return Positioned(
      right: 12,
      bottom: MediaQuery.of(context).size.height * 0.42 + 16,
      child: MapControls(
        onMyLocation: _centerToMyLocation,
        onFocusLeader: () {
          final memberLocations = ref.watch(
            memberLocationsProvider(widget.touringId),
          );
          memberLocations.whenData((members) => _centerToLeader(members));
        },
        onShowAllMembers: () {
          final memberLocations = ref.watch(
            memberLocationsProvider(widget.touringId),
          );
          memberLocations.whenData((members) => _fitAllMembers(members));
        },
        onZoomIn: _zoomIn,
        onZoomOut: _zoomOut,
        onChangeLayer: _changeLayer,
        onNavigateToDestination: _navigateToDestination,
      ),
    );
  }
}
