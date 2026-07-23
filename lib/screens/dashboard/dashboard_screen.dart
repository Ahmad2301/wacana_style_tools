import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/user_provider.dart';
import '../dashboard/home/home_screen.dart';
import '../dashboard/profile/profile_screen.dart';
import '../dashboard/profile/settings_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  static const Color accent = Color(0xFFE53935);
  int _index = 0;

  static const List<_NavItem> _navItems = [
    _NavItem(
      index: 0,
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      index: 1,
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profil',
    ),
    _NavItem(
      index: 2,
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
      label: 'Pengaturan',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userDocProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: userAsync.when(
        data: (u) {
          if (u == null) {
            return const Center(child: Text('Profil tidak ditemukan'));
          }
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _buildPage(),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: const Color(0xFFECECEC),
          borderRadius: BorderRadius.circular(36.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8.0,
              offset: const Offset(0, 2.0),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: _navItems.map((item) {
            return _buildNavItem(item);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPage() {
    switch (_index) {
      case 0:
        return const HomeScreen(key: ValueKey('home'));
      case 1:
        return const ProfileScreen(key: ValueKey('profile'));
      case 2:
        return const SettingsScreen(key: ValueKey('settings'));
      default:
        return const HomeScreen(key: ValueKey('home'));
    }
  }

  Widget _buildNavItem(_NavItem item) {
    final bool isSelected = _index == item.index;

    return GestureDetector(
      onTap: () {
        setState(() => _index = item.index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(24.0),
              boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6.0,
                    offset: const Offset(0, 2.0),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? item.activeIcon : item.icon,
              color: accent,
              size: 26.0,
            ),
            const SizedBox(width: 6.0),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final int index;
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.index,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
