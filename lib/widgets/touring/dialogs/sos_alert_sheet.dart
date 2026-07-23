import 'package:flutter/material.dart';

import '../../../config/firestore_fields.dart';

/// SOS Alert Sheet — tampil saat anggota menekan SOS
///
/// Fitur:
/// - Marker merah berkedip
/// - Notifikasi ke semua anggota
/// - Map auto-focus ke anggota yang SOS
/// - Informasi anggota yang SOS
class SosAlertSheet extends StatelessWidget {
  final Map<String, dynamic> memberData;
  final VoidCallback? onCenterToMember;
  final VoidCallback? onCallHelp;

  const SosAlertSheet({
    super.key,
    required this.memberData,
    this.onCenterToMember,
    this.onCallHelp,
  });

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    final name = (memberData[FirestoreFields.name] ?? 'Anggota').toString();
    final motorcycle = (memberData[FirestoreFields.motorcycle] ?? '')
        .toString();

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
              // SOS Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _primaryRed.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  size: 44,
                  color: _primaryRed,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '🚨 SOS DARURAT',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _primaryRed,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$name membutuhkan bantuan!',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
                textAlign: TextAlign.center,
              ),
              if (motorcycle.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Motor: $motorcycle',
                    style: const TextStyle(fontSize: 14, color: _textLight),
                  ),
                ),
              const SizedBox(height: 24),
              // Actions
              Row(
                children: [
                  if (onCenterToMember != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCenterToMember,
                        icon: const Icon(Icons.my_location_rounded),
                        label: const Text('Lihat Lokasi'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primaryRed,
                          side: const BorderSide(color: _primaryRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  if (onCenterToMember != null && onCallHelp != null)
                    const SizedBox(width: 12),
                  if (onCallHelp != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onCallHelp,
                        icon: const Icon(Icons.phone_rounded),
                        label: const Text('Hubungi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryRed,
                          foregroundColor: _white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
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
}
