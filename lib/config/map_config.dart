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
class MapConfig {
  /// API Key MapTiler
  static const String apiKey = 'bOqQ64mW18sGQQbH8G0i';

  /// Streets — Peta jalan modern (default untuk touring)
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
    MapLayer(name: 'Streets', url: streets, icon: 'map'),
    MapLayer(name: 'Outdoor', url: outdoor, icon: 'terrain'),
    MapLayer(name: 'Satellite', url: satellite, icon: 'satellite'),
    MapLayer(name: 'Hybrid', url: hybrid, icon: 'layers'),
  ];

  /// User Agent untuk request tile
  static const String userAgentPackageName = 'com.wacana.style.tools';
}

/// Model untuk layer peta
class MapLayer {
  final String name;
  final String url;
  final String icon;

  const MapLayer({required this.name, required this.url, required this.icon});
}
