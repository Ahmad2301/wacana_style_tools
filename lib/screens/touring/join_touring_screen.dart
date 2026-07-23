import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/firestore_fields.dart';
import '../../providers/providers.dart';
import '../../providers/user_provider.dart';
import 'touring_room_screen.dart';

class JoinTouringScreen extends ConsumerStatefulWidget {
  const JoinTouringScreen({super.key});

  @override
  ConsumerState<JoinTouringScreen> createState() => _JoinTouringScreenState();
}

class _JoinTouringScreenState extends ConsumerState<JoinTouringScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _codeController = TextEditingController();
  final _linkController = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _publicTourings = [];
  bool _isLoadingPublic = false;

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPublicTourings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _codeController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _loadPublicTourings() async {
    setState(() => _isLoadingPublic = true);
    try {
      final firestore = ref.read(firestoreServiceProvider);
      final tourings = await firestore.getPublicTourings();
      if (mounted) {
        setState(() => _publicTourings = tourings);
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isLoadingPublic = false);
      }
    }
  }

  Future<void> _joinByCode(String code) async {
    if (code.trim().isEmpty) {
      _showSnackBar('Masukkan kode touring');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final firestore = ref.read(firestoreServiceProvider);
      final uid = ref.read(currentUidProvider);

      if (uid == null) {
        _showSnackBar('Silakan login terlebih dahulu');
        return;
      }

      final touringData = await firestore.findTouringByInviteCode(
        code.trim().toUpperCase(),
      );

      if (touringData == null) {
        _showSnackBar('Kode touring tidak ditemukan');
        return;
      }

      final touringId = touringData[FirestoreFields.touringId] as String;

      // Check if already a member
      final isMember = await firestore.isMember(touringId: touringId, uid: uid);
      if (isMember) {
        // Already member, go to room directly
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => TouringRoomScreen(touringId: touringId),
            ),
          );
        }
        return;
      }

      // Check member limit
      final maxMembers = touringData[FirestoreFields.maxMembers] as int? ?? 20;
      final currentMembers = touringData[FirestoreFields.members] as int? ?? 0;
      if (currentMembers >= maxMembers) {
        _showSnackBar('Touring sudah penuh');
        return;
      }

      // Join
      await firestore.addMember(touringId: touringId, uid: uid, role: 'member');

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TouringRoomScreen(touringId: touringId),
          ),
        );
      }
    } catch (e) {
      _showSnackBar('Gagal bergabung: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _primaryRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _white,
      appBar: AppBar(
        title: const Text('Gabung Touring'),
        backgroundColor: _white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: _primaryRed,
          labelColor: _primaryRed,
          unselectedLabelColor: _textLight,
          tabs: const [
            Tab(icon: Icon(Icons.vpn_key_rounded), text: 'Kode'),
            Tab(icon: Icon(Icons.list_rounded), text: 'Publik'),
            Tab(icon: Icon(Icons.link_rounded), text: 'Link'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [_buildCodeTab(), _buildPublicTab(), _buildLinkTab()],
        ),
      ),
    );
  }

  Widget _buildCodeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _primaryRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.vpn_key_rounded,
              size: 40,
              color: _primaryRed,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Masukkan Kode Touring',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kode terdiri dari 6 karakter huruf dan angka',
            style: TextStyle(fontSize: 13, color: _textLight),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
              color: _primaryRed,
            ),
            maxLength: 6,
            decoration: InputDecoration(
              hintText: 'XXXXXX',
              hintStyle: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
                color: _textLight.withOpacity(0.3),
              ),
              counterText: '',
              filled: true,
              fillColor: _cardBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),
            ),
            onFieldSubmitted: (v) => _joinByCode(v),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () => _joinByCode(_codeController.text),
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
                      'Gabung',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublicTab() {
    if (_isLoadingPublic) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_publicTourings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: _textLight.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada touring publik',
              style: TextStyle(fontSize: 16, color: _textLight),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loadPublicTourings,
              child: const Text('Muat Ulang'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPublicTourings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _publicTourings.length,
        itemBuilder: (context, index) {
          final touring = _publicTourings[index];
          return _buildPublicTouringCard(touring);
        },
      ),
    );
  }

  Widget _buildPublicTouringCard(Map<String, dynamic> touring) {
    final title = touring[FirestoreFields.title] as String? ?? 'Touring';
    final destination = touring[FirestoreFields.destination] as String? ?? '';
    final memberCount = touring[FirestoreFields.members] as int? ?? 0;
    final maxMembers = touring[FirestoreFields.maxMembers] as int? ?? 20;
    final inviteCode = touring[FirestoreFields.inviteCode] as String? ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _joinByCode(inviteCode),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 56,
                decoration: BoxDecoration(
                  color: _primaryRed,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: _textLight,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            destination,
                            style: const TextStyle(
                              fontSize: 13,
                              color: _textLight,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 14,
                          color: _textLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$memberCount/$maxMembers anggota',
                          style: const TextStyle(
                            fontSize: 12,
                            color: _textLight,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _primaryRed.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Publik',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _primaryRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _textLight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLinkTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _primaryRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.link_rounded, size: 40, color: _primaryRed),
          ),
          const SizedBox(height: 24),
          const Text(
            'Tempel Link Undangan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Link format: wacanastyle://join/KODE',
            style: TextStyle(fontSize: 13, color: _textLight),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _linkController,
            decoration: InputDecoration(
              hintText: 'Tempel link di sini...',
              prefixIcon: const Icon(Icons.link_rounded, color: _textLight),
              filled: true,
              fillColor: _cardBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                final text = _linkController.text.trim();
                if (text.isEmpty) {
                  _showSnackBar('Masukkan link undangan');
                  return;
                }
                // Extract code from link
                final parts = text.split('/');
                final code = parts.last;
                _joinByCode(code);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: _white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Gabung',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
