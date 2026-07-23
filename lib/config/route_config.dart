/// Konfigurasi Routing OSRM
///
/// Menggunakan server OSRM publik (gratis, tanpa API key).
/// Daftar server OSRM publik:
/// - router.project-osrm.org (default, tanpa rate limit ketat)
///
/// Untuk production, disarankan self-host OSRM dengan data Indonesia.
class RouteConfig {
  /// Base URL untuk OSRM public server
  static const String osrmBaseUrl = 'https://router.project-osrm.org';

  /// Profile routing: 'driving' (default), 'cycling', 'walking'
  static const String osrmProfile = 'driving';

  /// Endpoint route
  static String get routeUrl => '$osrmBaseUrl/route/v1/$osrmProfile';

  /// Endpoint match (map matching - snap GPS ke jalan)
  static String get matchUrl => '$osrmBaseUrl/match/v1/$osrmProfile';

  /// Endpoint nearest (cari jalan terdekat)
  static String get nearestUrl => '$osrmBaseUrl/nearest/v1/$osrmProfile';

  /// Endpoint trip (optimasi rute multi-point)
  static String get tripUrl => '$osrmBaseUrl/trip/v1/$osrmProfile';

  /// Endpoint table (distance matrix)
  static String get tableUrl => '$osrmBaseUrl/table/v1/$osrmProfile';

  /// Tipe geometri: 'polyline' (encoded) atau 'geojson'
  static const String geometryType = 'polyline';

  /// Apakah mengembalikan steps (instruksi belok)
  static const bool steps = true;

  /// Apakah mengembalikan alternatif rute
  static const bool alternatives = true;

  /// Bahasa untuk instruksi
  static const String language = 'id';

  /// User Agent untuk request
  static const String userAgent = 'WacanaStyleTools/1.0';

  /// Radius dalam meter untuk mencari jalan terdekat dari GPS
  static const double snapRadiusMeters = 50.0;

  /// Jarak toleransi (meter) untuk off-route detection
  static const double offRouteThresholdMeters = 100.0;

  /// Interval route recalculation (detik)
  static const int recalculateIntervalSeconds = 15;
}

