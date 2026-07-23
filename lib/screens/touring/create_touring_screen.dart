import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/constants.dart';
import '../../config/firestore_fields.dart';
import '../../providers/providers.dart';
import '../../providers/user_provider.dart';
import '../../widgets/touring/map_picker_sheet.dart';
import 'touring_room_screen.dart';

class CreateTouringScreen extends ConsumerStatefulWidget {
  const CreateTouringScreen({super.key});

  @override
  ConsumerState<CreateTouringScreen> createState() =>
      _CreateTouringScreenState();
}

class _CreateTouringScreenState extends ConsumerState<CreateTouringScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _destinationController = TextEditingController();
  final _meetingPointController = TextEditingController();

  int _maxMembers = 20;
  bool _isLoading = false;
  bool _isPrivate = false;

  // Meeting Point
  double? _meetingLat;
  double? _meetingLng;
  String _meetingAddress = '';

  // Destination
  double? _destLat;
  double? _destLng;
  String _destAddress = '';

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    _meetingPointController.dispose();
    super.dispose();
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        AppConstants.inviteCodeLength,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  Future<void> _pickMeetingPoint() async {
    final result = await MapPickerSheet.show(
      context,
      initialLatitude: _meetingLat,
      initialLongitude: _meetingLng,
      initialAddress: _meetingAddress.isNotEmpty ? _meetingAddress : null,
    );

    if (result != null && mounted) {
      setState(() {
        _meetingLat = result.latitude;
        _meetingLng = result.longitude;
        _meetingAddress = result.address;
        _meetingPointController.text = result.address;
      });
    }
  }

  Future<void> _pickDestination() async {
    final result = await MapPickerSheet.show(
      context,
      initialLatitude: _destLat,
      initialLongitude: _destLng,
      initialAddress: _destAddress.isNotEmpty ? _destAddress : null,
    );

    if (result != null && mounted) {
      setState(() {
        _destLat = result.latitude;
        _destLng = result.longitude;
        _destAddress = result.address;
        _destinationController.text = result.address;
      });
    }
  }

  Future<void> _createTouring() async {
    if (!_formKey.currentState!.validate()) return;

    if (_meetingLat == null || _meetingLng == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan pilih Meeting Point di peta'),
            backgroundColor: _primaryRed,
          ),
        );
      }
      return;
    }

    if (_destLat == null || _destLng == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan pilih Tujuan di peta'),
            backgroundColor: _primaryRed,
          ),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final firestore = ref.read(firestoreServiceProvider);
      final uid = ref.read(currentUidProvider);

      if (uid == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Silakan login terlebih dahulu')),
          );
        }
        return;
      }

      // Generate unique invite code
      String inviteCode;
      int attempts = 0;
      do {
        inviteCode = _generateInviteCode();
        attempts++;
        if (attempts > 10) {
          throw Exception('Gagal generate kode unik');
        }
      } while (await firestore.isInviteCodeTaken(inviteCode));

      // Touring langsung LIVE saat dibuat
      final touringData = <String, dynamic>{
        FirestoreFields.title: _titleController.text.trim(),
        FirestoreFields.destination: _destinationController.text.trim(),
        FirestoreFields.meetingPoint: _meetingPointController.text.trim(),
        FirestoreFields.meetingPointGeo: GeoPoint(_meetingLat!, _meetingLng!),
        if (_destLat != null && _destLng != null)
          FirestoreFields.destinationGeo: GeoPoint(_destLat!, _destLng!),
        FirestoreFields.ownerUid: uid,
        FirestoreFields.status: FirestoreFields.statusOngoing, // LIVE
        FirestoreFields.visibility: _isPrivate
            ? FirestoreFields.visibilityPrivate
            : FirestoreFields.visibilityPublic,
        FirestoreFields.startTime: firestore.serverTimestamp,
        FirestoreFields.maxMembers: _maxMembers,
        FirestoreFields.inviteCode: inviteCode,
        FirestoreFields.isLiveActive: true, // Langsung aktif
        FirestoreFields.members: 0,
        FirestoreFields.createdAt: firestore.serverTimestamp,
      };

      final touringId = await firestore.createTouring(touringData);

      // Add creator as member with leader role
      await firestore.addMember(touringId: touringId, uid: uid, role: 'leader');

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TouringRoomScreen(touringId: touringId),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal membuat touring: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _white,
      appBar: AppBar(
        title: const Text('Buat Touring Baru'),
        backgroundColor: _white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                // 1. Nama Touring
                _buildTextField(
                  controller: _titleController,
                  label: 'Nama Touring',
                  hint: 'Contoh: Touring Gunung Salak',
                  icon: Icons.route_rounded,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama touring wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),

                // 2. Meeting Point
                _buildMapPickerField(
                  label: 'Meeting Point',
                  hint: 'Ketuk untuk pilih lokasi di peta',
                  icon: Icons.place_rounded,
                  value: _meetingPointController.text,
                  onTap: _pickMeetingPoint,
                ),
                const SizedBox(height: 16),

                // 3. Destination
                _buildMapPickerField(
                  label: 'Tujuan',
                  hint: 'Cari lokasi tujuan (contoh: Pantai Widuri)',
                  icon: Icons.location_on_outlined,
                  value: _destinationController.text,
                  onTap: _pickDestination,
                ),
                const SizedBox(height: 16),

                // 4. Maksimal Peserta
                _buildMemberCountSelector(),
                const SizedBox(height: 16),

                // 5. Visibility
                _buildVisibilityToggle(),
                const SizedBox(height: 32),

                // 6. Tombol Buat Touring
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _createTouring,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryRed,
                      foregroundColor: _white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Buat Touring',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: _textLight),
            filled: true,
            fillColor: _cardBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapPickerField({
    required String label,
    required String hint,
    required IconData icon,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: value.isNotEmpty
                    ? _primaryRed.withOpacity(0.3)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: _textLight, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value.isNotEmpty ? value : hint,
                        style: TextStyle(
                          fontSize: 14,
                          color: value.isNotEmpty ? _textDark : _textLight,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (label == 'Meeting Point' && _meetingLat != null)
                        Text(
                          '${_meetingLat!.toStringAsFixed(4)}, ${_meetingLng!.toStringAsFixed(4)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: _textLight,
                          ),
                        ),
                      if (label == 'Tujuan' && _destLat != null)
                        Text(
                          '${_destLat!.toStringAsFixed(4)}, ${_destLng!.toStringAsFixed(4)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: _textLight,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _primaryRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.open_in_full_rounded,
                    color: _primaryRed,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVisibilityToggle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Visibilitas',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildVisibilityOption(
                  icon: Icons.public_rounded,
                  label: 'Publik',
                  subtitle: 'Semua bisa lihat & gabung',
                  isSelected: !_isPrivate,
                  onTap: () => setState(() => _isPrivate = false),
                ),
              ),
              Expanded(
                child: _buildVisibilityOption(
                  icon: Icons.lock_rounded,
                  label: 'Privat',
                  subtitle: 'Hanya dengan kode',
                  isSelected: _isPrivate,
                  onTap: () => setState(() => _isPrivate = true),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVisibilityOption({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? _primaryRed.withOpacity(0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? _primaryRed : _textLight, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? _primaryRed : _textDark,
              ),
            ),
            Text(subtitle, style: TextStyle(fontSize: 10, color: _textLight)),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberCountSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Maksimal Anggota',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.people_outline, color: _textLight),
              const SizedBox(width: 12),
              Expanded(
                child: Slider(
                  value: _maxMembers.toDouble(),
                  min: 2,
                  max: 50,
                  divisions: 48,
                  activeColor: _primaryRed,
                  inactiveColor: _primaryRed.withOpacity(0.2),
                  label: '$_maxMembers',
                  onChanged: (v) => setState(() => _maxMembers = v.round()),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$_maxMembers',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _primaryRed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
