import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'dart:async';

import '../../config/map_config.dart';
import '../../services/geocoding_service.dart';

/// Result dari Map Picker
class MapPickerResult {
  final double latitude;
  final double longitude;
  final String address;

  const MapPickerResult({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

/// Full-screen map picker untuk memilih Meeting Point / Destination
///
/// Fitur:
/// - Ambil otomatis lokasi GPS pengguna
/// - Geser peta → pin tetap di tengah
/// - Ketuk titik pada peta
/// - Cari lokasi menggunakan MapTiler Geocoding
/// - Tampilkan alamat hasil reverse geocoding
/// - Ganti layer peta (Streets, Outdoor, Satellite, Hybrid)
class MapPickerSheet extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialAddress;

  const MapPickerSheet({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialAddress,
  });

  /// Menampilkan Map Picker dan mengembalikan result
  static Future<MapPickerResult?> show(
    BuildContext context, {
    double? initialLatitude,
    double? initialLongitude,
    String? initialAddress,
  }) {
    return Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerSheet(
          initialLatitude: initialLatitude,
          initialLongitude: initialLongitude,
          initialAddress: initialAddress,
        ),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  State<MapPickerSheet> createState() => _MapPickerSheetState();
}

class _MapPickerSheetState extends State<MapPickerSheet> {
  final MapController _mapController = MapController();
  final GeocodingService _geocodingService = GeocodingService();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  double _selectedLat = -6.2088;
  double _selectedLng = 106.8456;
  String _selectedAddress = '';
  bool _isLoading = false;
  bool _isGettingLocation = true;
  List<GeocodingResult> _searchResults = [];
  bool _showSearchResults = false;
  int _currentMapLayer = 0;

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    _initLocation();
    _searchFocusNode.addListener(_onSearchFocusChange);
  }

  @override
  void dispose() {
    _mapController.dispose();
    _geocodingService.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      // Cek permission lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        if (!mounted) return;

        setState(() {
          _selectedLat = position.latitude;
          _selectedLng = position.longitude;
          _selectedAddress = '📍 Mengambil alamat...';
        });

        _mapController.move(LatLng(_selectedLat, _selectedLng), 16.0);

        // Reverse geocode untuk dapat alamat
        final result = await _geocodingService.reverseGeocode(
          latitude: _selectedLat,
          longitude: _selectedLng,
        );

        if (!mounted) return;

        setState(() {
          _selectedAddress =
              result?.displayName ??
              '${_selectedLat.toStringAsFixed(4)}, ${_selectedLng.toStringAsFixed(4)}';
          _searchController.text = _selectedAddress;
          _isGettingLocation = false;
        });
      } else {
        // Jika permission ditolak, gunakan lokasi default atau initial
        if (!mounted) return;
        setState(() => _isGettingLocation = false);

        if (widget.initialLatitude != null && widget.initialLongitude != null) {
          _selectedLat = widget.initialLatitude!;
          _selectedLng = widget.initialLongitude!;
          _mapController.move(LatLng(_selectedLat, _selectedLng), 15.0);
        }
        if (widget.initialAddress != null) {
          _selectedAddress = widget.initialAddress!;
          _searchController.text = widget.initialAddress!;
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isGettingLocation = false);

      if (widget.initialLatitude != null && widget.initialLongitude != null) {
        _selectedLat = widget.initialLatitude!;
        _selectedLng = widget.initialLongitude!;
        _mapController.move(LatLng(_selectedLat, _selectedLng), 15.0);
      }
      if (widget.initialAddress != null) {
        _selectedAddress = widget.initialAddress!;
        _searchController.text = widget.initialAddress!;
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;

      setState(() {
        _selectedLat = position.latitude;
        _selectedLng = position.longitude;
        _selectedAddress = '📍 Mengambil alamat...';
      });

      _mapController.move(LatLng(_selectedLat, _selectedLng), 16.0);

      final result = await _geocodingService.reverseGeocode(
        latitude: _selectedLat,
        longitude: _selectedLng,
      );

      if (!mounted) return;

      setState(() {
        _selectedAddress =
            result?.displayName ??
            '${_selectedLat.toStringAsFixed(4)}, ${_selectedLng.toStringAsFixed(4)}';
        _searchController.text = _selectedAddress;
        _isGettingLocation = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isGettingLocation = false);
    }
  }

  void _onSearchFocusChange() {
    setState(() {
      _showSearchResults =
          _searchFocusNode.hasFocus && _searchResults.isNotEmpty;
    });
  }

  Future<void> _onSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
      });
      return;
    }

    setState(() => _isLoading = true);
    final results = await _geocodingService.searchLocation(query);
    setState(() {
      _searchResults = results;
      _showSearchResults = results.isNotEmpty && _searchFocusNode.hasFocus;
      _isLoading = false;
    });
  }

  void _onSelectSearchResult(GeocodingResult result) {
    setState(() {
      _selectedLat = result.latitude;
      _selectedLng = result.longitude;
      _selectedAddress = result.displayName;
      _searchController.text = result.displayName;
      _showSearchResults = false;
      _searchFocusNode.unfocus();
    });
    _mapController.move(LatLng(_selectedLat, _selectedLng), 16.0);
  }

  Future<void> _onMapTap(TapPosition tapPosition, LatLng point) async {
    setState(() {
      _selectedLat = point.latitude;
      _selectedLng = point.longitude;
      _selectedAddress = 'Mendapatkan alamat...';
    });

    final result = await _geocodingService.reverseGeocode(
      latitude: _selectedLat,
      longitude: _selectedLng,
    );

    if (mounted) {
      setState(() {
        _selectedAddress =
            result?.displayName ??
            '${_selectedLat.toStringAsFixed(4)}, ${_selectedLng.toStringAsFixed(4)}';
        _searchController.text = _selectedAddress;
      });
    }
  }

  Future<void> _onMapMoved() async {
    final center = _mapController.camera.center;

    final distance = Geolocator.distanceBetween(
      _selectedLat,
      _selectedLng,
      center.latitude,
      center.longitude,
    );
    if (distance < 10) return;

    setState(() {
      _selectedLat = center.latitude;
      _selectedLng = center.longitude;
      _selectedAddress = 'Mendapatkan alamat...';
    });

    final result = await _geocodingService.reverseGeocode(
      latitude: _selectedLat,
      longitude: _selectedLng,
    );

    if (mounted) {
      setState(() {
        _selectedAddress =
            result?.displayName ??
            '${_selectedLat.toStringAsFixed(4)}, ${_selectedLng.toStringAsFixed(4)}';
        _searchController.text = _selectedAddress;
      });
    }
  }

  void _onConfirm() {
    Navigator.pop(
      context,
      MapPickerResult(
        latitude: _selectedLat,
        longitude: _selectedLng,
        address: _selectedAddress,
      ),
    );
  }

  void _changeLayer() {
    final nextIndex = (_currentMapLayer + 1) % MapConfig.layers.length;
    setState(() => _currentMapLayer = nextIndex);
  }

  @override
  Widget build(BuildContext context) {
    final currentLayer = MapConfig.layers[_currentMapLayer];

    return Scaffold(
      backgroundColor: _white,
      appBar: AppBar(
        title: const Text('Pilih Lokasi'),
        backgroundColor: _white,
        actions: [
          IconButton(
            icon: const Icon(Icons.layers_rounded),
            tooltip: 'Ganti Layer (${currentLayer.name})',
            onPressed: _changeLayer,
          ),
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            tooltip: 'Lokasi Saya',
            onPressed: _getCurrentLocation,
          ),
          TextButton(
            onPressed: _onConfirm,
            child: const Text(
              'Konfirmasi',
              style: TextStyle(color: _primaryRed, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map dengan MapTiler tiles
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(_selectedLat, _selectedLng),
              initialZoom: 15.0,
              onTap: _onMapTap,
              onMapEvent: (event) {
                if (event is MapEventMoveEnd) {
                  _onMapMoved();
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: currentLayer.url,
                userAgentPackageName: MapConfig.userAgentPackageName,
              ),
            ],
          ),

          // Loading overlay saat mengambil GPS
          if (_isGettingLocation)
            Positioned.fill(
              child: Container(
                color: Colors.black26,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 12),
                      Text(
                        'Mendapatkan lokasi Anda...',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Pin tetap di tengah layar
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: Color(0xFFE53935),
                  size: 44,
                ),
              ],
            ),
          ),

          // Search bar di atas
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: _white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _onSearch,
                    decoration: InputDecoration(
                      hintText: 'Cari lokasi...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: _textLight,
                      ),
                      suffixIcon: _isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                _onSearch('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: _white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                // Search results
                if (_showSearchResults)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    constraints: const BoxConstraints(maxHeight: 250),
                    decoration: BoxDecoration(
                      color: _white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final result = _searchResults[index];
                        return ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.location_on_outlined,
                            color: _primaryRed,
                            size: 20,
                          ),
                          title: Text(
                            result.displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                          subtitle:
                              (result.city != null || result.region != null)
                              ? Text(
                                  '${result.city ?? ""}${result.city != null && result.region != null ? ", " : ""}${result.region ?? ""}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: _textLight,
                                  ),
                                )
                              : null,
                          onTap: () => _onSelectSearchResult(result),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Layer + instructions indicator
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        currentLayer.icon == 'map'
                            ? Icons.map_rounded
                            : currentLayer.icon == 'terrain'
                            ? Icons.terrain_rounded
                            : currentLayer.icon == 'satellite'
                            ? Icons.satellite_alt_rounded
                            : Icons.layers_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        currentLayer.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Geser peta untuk memilih titik',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom info panel
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        color: _primaryRed,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _isGettingLocation
                              ? 'Mendapatkan lokasi...'
                              : _selectedAddress.isNotEmpty
                              ? _selectedAddress
                              : 'Geser peta atau ketuk untuk memilih lokasi',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: _selectedAddress.isNotEmpty
                                ? FontWeight.w500
                                : FontWeight.normal,
                            color: _selectedAddress.isNotEmpty
                                ? _textDark
                                : _textLight,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '${_selectedLat.toStringAsFixed(4)}, ${_selectedLng.toStringAsFixed(4)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: _textLight,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
