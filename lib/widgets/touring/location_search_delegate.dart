import 'package:flutter/material.dart';

import '../../services/geocoding_service.dart';

/// SearchDelegate untuk mencari lokasi tujuan menggunakan Nominatim
///
/// Mirip seperti Google Maps search
class LocationSearchDelegate extends SearchDelegate<GeocodingResult?> {
  final GeocodingService _geocodingService = GeocodingService();

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _textLight = Color(0xFF757575);

  @override
  String get searchFieldLabel => 'Cari tujuan...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: _textLight),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear_rounded),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return _buildRecentSearches();
    }
    return _buildSearchResults();
  }

  Widget _buildRecentSearches() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_rounded,
            size: 64,
            color: _textLight.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          const Text(
            'Cari lokasi tujuan',
            style: TextStyle(fontSize: 16, color: _textLight),
          ),
          const SizedBox(height: 8),
          const Text(
            'Contoh: Pantai Widuri, Alun-Alun Pemalang,\nSPBU Pemalang, Masjid Agung',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (query.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<List<GeocodingResult>>(
      future: _geocodingService.searchLocation(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'Gagal mencari lokasi: ${snapshot.error}',
                style: const TextStyle(color: _textLight),
              ),
            ),
          );
        }

        final results = snapshot.data ?? [];

        if (results.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: _textLight.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Lokasi tidak ditemukan',
                    style: TextStyle(fontSize: 16, color: _textLight),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Coba gunakan kata kunci yang berbeda',
                    style: TextStyle(fontSize: 13, color: _textLight),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final result = results[index];
            return ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _primaryRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: _primaryRed,
                  size: 22,
                ),
              ),
              title: Text(
                result.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                '${result.city ?? ""}${result.city != null && result.region != null ? ", " : ""}${result.region ?? ""}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: _textLight,
              ),
              onTap: () => close(context, result),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _geocodingService.dispose();
    super.dispose();
  }
}
