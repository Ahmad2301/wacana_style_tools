import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/user_provider.dart';
import '../../../models/touring.dart';
import '../../../providers/providers.dart';
import '../../touring/live_touring_screen.dart';
import 'widgets/tool_card.dart';
import 'widgets/notification_card.dart';
import 'widgets/touring_card.dart';

final recentTouringsProvider = FutureProvider<List<Touring>>((ref) async {
  final firestore = ref.read(firestoreServiceProvider);
  final data = await firestore.getRecentTourings(limit: 5);
  return data.map((json) {
    // We need to construct Touring from map; use a dummy doc snapshot
    return Touring(
      touringId: json['touringId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      destination: json['destination'] ?? '',
      meetingPoint: json['meetingPoint'] ?? '',
      ownerUid: json['ownerUid'] ?? '',
      status: TouringStatus.fromString(json['status'] as String?),
      startTime: (json['startTime'] as dynamic)?.toDate() ?? DateTime.now(),
      memberCount: json['members'] ?? 0,
      createdAt: (json['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }).toList();
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _cardBg = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userDocProvider);

    return Container(
      color: _white,
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== HEADER =====
              userAsync.when(
                data: (u) => _buildHeader(u),
                loading: () => _buildHeader(null),
                error: (_, __) => _buildHeader(null),
              ),
              const SizedBox(height: 24),

              // ===== TOOLS GRID =====
              _buildSectionTitle('Tools'),
              const SizedBox(height: 12),
              _buildToolsGrid(),
              const SizedBox(height: 24),

              // ===== TOURING TERBARU =====
              _buildSectionTitle('Touring Terbaru'),
              const SizedBox(height: 12),
              _buildRecentTourings(ref),
              const SizedBox(height: 24),

              // ===== NOTIFIKASI =====
              _buildSectionTitle('Notifikasi'),
              const SizedBox(height: 12),
              _buildNotifications(),
              const SizedBox(height: 4),

              Center(
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(foregroundColor: _textLight),
                  child: const Text(
                    'Lihat lainnya...',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(dynamic user) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeIn,
      builder: (context, value, child) {
        return Opacity(opacity: value, child: child);
      },
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 28,
            backgroundColor: _cardBg,
            backgroundImage:
                (user != null &&
                    user.photoUrl.isNotEmpty &&
                    user.photoUrl != 'default_avatar')
                ? NetworkImage(user.photoUrl)
                : null,
            child:
                (user == null ||
                    user.photoUrl.isEmpty ||
                    user.photoUrl == 'default_avatar')
                ? const Icon(Icons.person_rounded, size: 30, color: _textLight)
                : null,
          ),
          const SizedBox(width: 12),
          // Greeting
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user != null ? 'Halo, ${user.name}' : 'Halo, Pengguna',
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (user != null && user.community.isNotEmpty)
                  Text(
                    user.community,
                    style: const TextStyle(color: _textLight, fontSize: 13),
                  ),
              ],
            ),
          ),
          // Logo
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Transform.rotate(
                angle: -0.08,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  color: _primaryRed,
                  child: const Text(
                    'WACANA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        const SizedBox(
          height: 24,
          child: VerticalDivider(thickness: 3, color: _primaryRed),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _textDark,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: () {},
          child: const Text(
            'Lihat Semua',
            style: TextStyle(
              color: _primaryRed,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToolsGrid() {
    final tools = [
      _ToolItem(icon: Icons.location_on_rounded, label: 'Live Lokasi'),
      _ToolItem(icon: Icons.route_rounded, label: 'Touring'),
      _ToolItem(icon: Icons.chat_bubble_rounded, label: 'Chat'),
      _ToolItem(icon: Icons.headphones_rounded, label: 'Playlist'),
      _ToolItem(icon: Icons.upload_file_rounded, label: 'Share Dok'),
      _ToolItem(icon: Icons.photo_library_rounded, label: 'Galeri'),
      _ToolItem(icon: Icons.warning_rounded, label: 'SOS'),
      _ToolItem(icon: Icons.notifications_rounded, label: 'Notif'),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 4,
          childAspectRatio: 0.85,
        ),
        itemCount: tools.length,
        itemBuilder: (context, index) {
          return ToolCard(
            icon: tools[index].icon,
            title: tools[index].label,
            onTap: () {
              _handleToolNavigation(context, tools[index].label);
            },
          );
        },
      ),
    );
  }

  Widget _buildRecentTourings(WidgetRef ref) {
    final touringsAsync = ref.watch(recentTouringsProvider);

    return touringsAsync.when(
      data: (tourings) {
        if (tourings.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Center(
              child: Column(
                children: [
                  Icon(Icons.route_outlined, size: 40, color: _textLight),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada touring',
                    style: TextStyle(color: _textLight, fontSize: 14),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: tourings
              .map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TouringCard(touring: t, onTap: () {}),
                ),
              )
              .toList(),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (e, _) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Text(
            'Gagal memuat touring',
            style: TextStyle(color: _textLight, fontSize: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildNotifications() {
    final notifications = [
      _NotifItem(
        account: 'Sistem',
        message: 'Selamat datang di Wacana Style Tools!',
      ),
      _NotifItem(account: 'Komunitas', message: 'Ada touring baru minggu ini'),
    ];

    return Column(
      children: notifications
          .map(
            (n) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: NotificationCard(
                accountName: n.account,
                message: n.message,
              ),
            ),
          )
          .toList(),
    );
  }

  void _handleToolNavigation(BuildContext context, String label) {
    switch (label) {
      case 'Live Lokasi':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LiveTouringScreen()),
        );
        break;
      // Tools lain akan ditambahkan kemudian
      default:
        break;
    }
  }
}

class _ToolItem {
  final IconData icon;
  final String label;
  const _ToolItem({required this.icon, required this.label});
}

class _NotifItem {
  final String account;
  final String message;
  const _NotifItem({required this.account, required this.message});
}
