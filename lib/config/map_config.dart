/// Konfigurasi MapTiler
///
/// Ganti [apiKey] dengan API Key MapTiler milik Anda.
/// Daftar gratis di https://www.maptiler.com/cloud/
///
/// Style tersedia:
/// - streets   → Peta jalan modern (default)
/// - outdoor   → Peta alam untuk touring
/// - satellite → Citra satelit
/// - hybrid    → Satelit + label jalan
///
/// MapLibre GL Vector Tiles:
/// - Menggunakan vector tiles dari OpenFreeMap (gratis, tanpa API key)
/// - Atau MapTiler vector tiles (perlu API key, lebih detail)
class MapConfig {
  /// API Key MapTiler
  static const String apiKey = 'bOqQ64mW18sGQQbH8G0i';

  // ===== VECTOR TILES (OpenFreeMap - GRATIS, tanpa API key) =====
  /// OpenFreeMap vector tiles - gratis tanpa API key
  /// Sumber: https://openfreemap.org/
  static const String openFreeMapLight =
      'https://tiles.openfreemap.org/styles/liberty?lang=id';

  /// OpenFreeMap dark theme
  static const String openFreeMapDark =
      'https://tiles.openfreemap.org/styles/dark?lang=id';

  // ===== MAPTILER VECTOR TILES (perlu API key) =====
  /// MapTiler Streets — Vector tiles, tampilan lebih modern
  static const String maptilerStreetsVector =
      'https://api.maptiler.com/maps/streets-v2/style.json?key=$apiKey';

  /// MapTiler Outdoor — Vector tiles untuk alam
  static const String maptilerOutdoorVector =
      'https://api.maptiler.com/maps/outdoor-v2/style.json?key=$apiKey';

  /// MapTiler Satellite — Raster tiles
  static const String maptilerSatellite =
      'https://api.maptiler.com/maps/satellite/{z}/{x}/{y}.jpg?key=$apiKey';

  /// MapTiler Hybrid — Satelit + overlay label jalan
  static const String maptilerHybrid =
      'https://api.maptiler.com/maps/hybrid/{z}/{x}/{y}.jpg?key=$apiKey';

  /// Streets — Peta jalan modern (default untuk touring) - RASTER fallback
  static const String streets =
      'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=$apiKey';

  /// Outdoor — Peta alam, cocok untuk touring pegunungan
  static const String outdoor =
      'https://api.maptiler.com/maps/outdoor-v2/{z}/{x}/{y}.png?key=$apiKey';

  /// Satellite — Citra satelit
  static const String satellite =
      'https://api.maptiler.com/maps/satellite/{z}/{x}/{y}.jpg?key=$apiKey';

  /// Hybrid — Satelit + overlay label jalan
  static const String hybrid =
      'https://api.maptiler.com/maps/hybrid/{z}/{x}/{y}.jpg?key=$apiKey';

  /// Daftar layer yang tersedia untuk dipilih user
  static const List<MapLayer> layers = [
    MapLayer(
      name: 'Streets',
      url: streets,
      styleUrl: maptilerStreetsVector,
      icon: 'map',
      isVector: true,
    ),
    MapLayer(
      name: 'Outdoor',
      url: outdoor,
      styleUrl: maptilerOutdoorVector,
      icon: 'terrain',
      isVector: true,
    ),
    MapLayer(
      name: 'Satellite',
      url: satellite,
      icon: 'satellite',
      isVector: false,
    ),
    MapLayer(
      name: 'Hybrid',
      url: hybrid,
      icon: 'layers',
      isVector: false,
    ),
  ];

  /// User Agent untuk request tile
  static const String userAgentPackageName = 'com.wacana.style.tools';

  /// Default zoom level untuk peta
  static const double defaultZoom = 12.0;

  /// Min zoom level
  static const double minZoom = 3.0;

  /// Max zoom level
  static const double maxZoom = 19.0;

  /// Zoom level saat animasi follow mode aktif
  static const double followZoom = 16.0;

  /// Zoom level saat kecepatan tinggi (>60 km/h)
  static const double highSpeedZoom = 14.0;

  /// Zoom level saat kecepatan rendah (<30 km/h)
  static const double lowSpeedZoom = 17.0;

  /// Durasi animasi kamera (ms)
  static const int cameraAnimationDurationMs = 300;

  /// Durasi animasi marker (ms)
  static const int markerAnimationDurationMs = 1000;

  /// Interval update lokasi (detik)
  static const int locationUpdateInterval = 5;
}

/// Model untuk layer peta
class MapLayer {
  final String name;
  final String url;
  final String? styleUrl;
  final String icon;
  final bool isVector;

  const MapLayer({
    required this.name,
    required this.url,
    this.styleUrl,
    required this.icon,
    this.isVector = false,
  });
}
