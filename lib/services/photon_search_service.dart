import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class PhotonSearchResult {
  final String displayName;
  final String? street;
  final String? city;
  final String? state;
  final String? country;
  final String? postcode;
  final LatLng coordinates;

  const PhotonSearchResult({
    required this.displayName,
    this.street,
    this.city,
    this.state,
    this.country,
    this.postcode,
    required this.coordinates,
  });
}

class PhotonSearchService {
  final http.Client _client;
  static const String _baseUrl = 'https://photon.komoot.io';

  PhotonSearchService({http.Client? client})
      : _client = client ?? http.Client();

  Future<List<PhotonSearchResult>> search(String query,
      {int limit = 10}) async {
    if (query.trim().isEmpty) return [];
    try {
      final uri = Uri.parse('$_baseUrl/api').replace(queryParameters: {
        'q': query.trim(),
        'limit': limit.toString(),
        'lang': 'id',
      });
      final response = await _client.get(
        uri,
        headers: {'User-Agent': 'WacanaStyleTools/1.0'},
      );
      if (response.statusCode != 200) return [];
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final features = data['features'] as List<dynamic>? ?? [];
      return features
          .map((f) => _parseFeature(f as Map<String, dynamic>))
          .whereType<PhotonSearchResult>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<PhotonSearchResult?> reverseGeocode(LatLng position) async {
    try {
      final uri = Uri.parse('$_baseUrl/reverse').replace(queryParameters: {
        'lat': position.latitude.toString(),
        'lon': position.longitude.toString(),
        'lang': 'id',
      });
      final response = await _client.get(
        uri,
        headers: {'User-Agent': 'WacanaStyleTools/1.0'},
      );
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final features = data['features'] as List<dynamic>? ?? [];
      if (features.isEmpty) return null;
      return _parseFeature(features.first as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  PhotonSearchResult? _parseFeature(Map<String, dynamic> feature) {
    try {
      final geometry = feature['geometry'] as Map<String, dynamic>?;
      if (geometry == null) return null;
      final coords = geometry['coordinates'] as List<dynamic>;
      final lng = (coords[0] as num).toDouble();
      final lat = (coords[1] as num).toDouble();
      final properties =
          feature['properties'] as Map<String, dynamic>? ?? {};
      final name = properties['name'] as String? ?? '';
      final street = properties['street'] as String? ?? '';
      final city = properties['city'] as String? ?? '';
      final state = properties['state'] as String? ?? '';
      final country = properties['country'] as String? ?? '';
      final parts = <String>[];
      if (name.isNotEmpty) parts.add(name);
      if (street.isNotEmpty) parts.add(street);
      if (city.isNotEmpty) parts.add(city);
      if (state.isNotEmpty) parts.add(state);
      if (country.isNotEmpty) parts.add(country);
      final displayName = parts.join(', ');
      return PhotonSearchResult(
        displayName: displayName,
        street: street,
        city: city,
        state: state,
        country: country,
        postcode: properties['postcode'] as String?,
        coordinates: LatLng(lat, lng),
      );
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _client.close();
  }
}
