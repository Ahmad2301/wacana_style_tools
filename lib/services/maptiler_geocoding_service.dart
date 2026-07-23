import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import '../config/map_config.dart';

/// Result dari pencarian lokasi menggunakan MapTiler Geocoding API
class GeocodingResult {
  final double latitude;
  final double longitude;
  final String displayName;
  final String? address;
  final String? city;
  final String? region;
  final String? country;
  final String? postalCode;

  const GeocodingResult({
    required this.latitude,
    required this.longitude,
    required this.displayName,
    this.address,
    this.city,
    this.region,
    this.country,
    this.postalCode,
  });

  factory GeocodingResult.fromMapTiler(Map<String, dynamic> feature) {
    final center = feature['center'] as List<dynamic>;
    final lng = (center[0] as num).toDouble();
    final lat = (center[1] as num).toDouble();

    final properties = feature['properties'] as Map<String, dynamic>? ?? {};
    final context = feature['context'] as List<dynamic>? ?? [];

    String? city;
    String? region;
    String? country;
    String? postalCode;
    String? address;

    for (final ctx in context) {
      final ctxMap = ctx as Map<String, dynamic>;
      final text = ctxMap['text'] as String? ?? '';
      final kind = ctxMap['kind'] as String? ?? '';

      switch (kind) {
        case 'locality':
        case 'place':
          city = text;
          break;
        case 'region':
          region = text;
          break;
        case 'country':
          country = text;
          break;
        case 'postal_code':
          postalCode = text;
          break;
      }
    }

    address = properties['address'] as String?;

    final placeName =
        properties['name'] as String? ??
        properties['display_name'] as String? ??
        feature['place_name'] as String? ??
        '';

    return GeocodingResult(
      latitude: lat,
      longitude: lng,
      displayName: placeName,
      address: address,
      city: city,
      region: region,
      country: country,
      postalCode: postalCode,
    );
  }
}

/// Service untuk geocoding menggunakan MapTiler Geocoding API
///
/// Membutuhkan API Key MapTiler yang dikonfigurasi di [MapConfig]
class MapTilerGeocodingService {
  final http.Client _client;
  Timer? _debounceTimer;

  MapTilerGeocodingService({http.Client? client})
    : _client = client ?? http.Client();

  String get _apiKey => MapConfig.apiKey;

  String get _baseUrl => 'https://api.maptiler.com/geocoding';

  /// Mencari lokasi berdasarkan query teks
  /// Menggunakan MapTiler Geocoding API forward search
  Future<List<GeocodingResult>> searchLocation(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri =
          Uri.parse(
            '$_baseUrl/${Uri.encodeComponent(query.trim())}.json',
          ).replace(
            queryParameters: {
              'key': _apiKey,
              'limit': '10',
              'language': 'id',
              'country': 'id',
              'types': 'locality,place,address,poi,neighborhood',
            },
          );

      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'User-Agent': MapConfig.userAgentPackageName,
        },
      );

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final features = data['features'] as List<dynamic>? ?? [];

      return features
          .map((f) => GeocodingResult.fromMapTiler(f as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Reverse geocoding: dapatkan alamat dari koordinat
  Future<GeocodingResult?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/$longitude,$latitude.json').replace(
        queryParameters: {
          'key': _apiKey,
          'language': 'id',
          'types': 'locality,place,address,poi,neighborhood',
        },
      );

      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'User-Agent': MapConfig.userAgentPackageName,
        },
      );

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final features = data['features'] as List<dynamic>? ?? [];

      if (features.isEmpty) return null;

      return GeocodingResult.fromMapTiler(
        features.first as Map<String, dynamic>,
      );
    } catch (e) {
      return null;
    }
  }

  /// Mendapatkan saran pencarian dengan debounce
  Future<List<GeocodingResult>> debouncedSearch(
    String query, {
    Duration delay = const Duration(milliseconds: 500),
  }) async {
    final completer = Completer<List<GeocodingResult>>();

    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, () async {
      final results = await searchLocation(query);
      completer.complete(results);
    });

    return completer.future;
  }

  void dispose() {
    _debounceTimer?.cancel();
    _client.close();
  }
}
