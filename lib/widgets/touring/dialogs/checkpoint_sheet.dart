import 'package:flutter/material.dart';

import '../../../config/constants.dart';

/// Dialog untuk membuat Checkpoint oleh Leader
///
/// Tipe checkpoint:
/// ⛽ SPBU
/// 🅿️ Rest Area
/// 🕌 Masjid
/// 🍽️ Rumah Makan
/// 🚔 Pos Polisi
/// 🔧 Bengkel
class CheckpointSheet extends StatefulWidget {
  final double latitude;
  final double longitude;

  const CheckpointSheet({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<CheckpointSheet> createState() => _CheckpointSheetState();
}

class _CheckpointSheetState extends State<CheckpointSheet> {
  String _selectedType = AppConstants.checkpointTypeSpbu;
  final _nameController = TextEditingController();

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _checkpointIcon(String type) {
    switch (type) {
      case 'spbu':
        return '⛽';
      case 'rest_area':
        return '🅿️';
      case 'masjid':
        return '🕌';
      case 'rumah_makan':
        return '🍽️';
      case 'pos_polisi':
        return '🚔';
      case 'bengkel':
        return '🔧';
      default:
        return '📍';
    }
  }

  String _checkpointLabel(String type) {
    switch (type) {
      case 'spbu':
        return 'SPBU';
      case 'rest_area':
        return 'Rest Area';
      case 'masjid':
        return 'Masjid';
      case 'rumah_makan':
        return 'Rumah Makan';
      case 'pos_polisi':
        return 'Pos Polisi';
      case 'bengkel':
        return 'Bengkel';
      default:
        return 'Lainnya';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _primaryRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.flag_rounded,
                      color: _primaryRed,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Buat Checkpoint',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      Text(
                        'Tandai lokasi penting untuk anggota',
                        style: TextStyle(fontSize: 13, color: _textLight),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Nama checkpoint
              const Text(
                'Nama Checkpoint',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Contoh: SPBU Pertamina Cikampek',
                  prefixIcon: const Icon(
                    Icons.label_rounded,
                    color: _textLight,
                  ),
                  filled: true,
                  fillColor: _cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Tipe checkpoint
              const Text(
                'Tipe Checkpoint',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.checkpointTypes.map((type) {
                  final isSelected = _selectedType == type;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedType = type),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _primaryRed.withValues(alpha: 0.1)
                            : _cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? _primaryRed : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _checkpointIcon(type) + ' ' + _checkpointLabel(type),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? _primaryRed : _textDark,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textLight,
                        side: BorderSide(
                          color: _textLight.withValues(alpha: 0.3),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _onSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: _white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Buat'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _onSubmit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    Navigator.pop(context, {
      'name': name,
      'type': _selectedType,
      'latitude': widget.latitude,
      'longitude': widget.longitude,
    });
  }
}
