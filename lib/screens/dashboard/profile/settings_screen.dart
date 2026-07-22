import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: _white,
      appBar: AppBar(
        backgroundColor: _white,
        title: const Text(
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.bold, color: _textDark),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Edit Profile
          _buildMenuItem(
            icon: Icons.person_outline_rounded,
            title: 'Edit Profil',
            subtitle: 'Ubah data diri dan motor',
            onTap: () {
              // Will navigate to profile tab
            },
          ),
          const SizedBox(height: 8),

          // Dark Mode (Placeholder)
          _buildMenuSwitch(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Segera hadir',
            value: false,
            onChanged: (val) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur Dark Mode akan segera hadir'),
                ),
              );
            },
          ),
          const SizedBox(height: 8),

          // About
          _buildMenuItem(
            icon: Icons.info_outline_rounded,
            title: 'Tentang Aplikasi',
            subtitle: 'Wacana Style Tools v1.0.0',
            onTap: () => _showAboutDialog(context),
          ),
          const SizedBox(height: 8),

          // Privacy Policy
          _buildMenuItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Kebijakan Privasi',
            subtitle: 'Pelajari kebijakan privasi kami',
            onTap: () => _showPrivacyPolicy(context),
          ),
          const SizedBox(height: 24),

          // Logout
          Container(
            decoration: BoxDecoration(
              color: _grey,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _primaryRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: _primaryRed,
                  size: 24,
                ),
              ),
              title: const Text(
                'Keluar',
                style: TextStyle(
                  color: _primaryRed,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              subtitle: const Text(
                'Logout dari akun Anda',
                style: TextStyle(color: _textLight, fontSize: 13),
              ),
              onTap: () => _handleLogout(context, ref),
            ),
          ),
          const SizedBox(height: 32),

          // Footer
          const Center(
            child: Text(
              'Wacana Style Tools © 2024',
              style: TextStyle(color: _textLight, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _grey,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _primaryRed.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: _primaryRed, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: _textDark,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: _textLight, fontSize: 13),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: _textLight),
        onTap: onTap,
      ),
    );
  }

  Widget _buildMenuSwitch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _grey,
        borderRadius: BorderRadius.circular(16),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _primaryRed.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: _primaryRed, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: _textDark,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: _textLight, fontSize: 13),
        ),
        value: value,
        activeColor: _primaryRed,
        onChanged: onChanged,
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Wacana Style Tools',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.motorcycle_rounded, size: 48, color: _primaryRed),
            SizedBox(height: 12),
            Text(
              'Aplikasi komunitas touring motor.\n'
              'Kelola touring, live location, chat,\n'
              'dan berbagai fitur menarik lainnya.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _textLight),
            ),
            SizedBox(height: 16),
            Text(
              'Versi 1.0.0',
              style: TextStyle(fontWeight: FontWeight.bold, color: _textDark),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Kebijakan Privasi',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const SingleChildScrollView(
          child: Text(
            'Wacana Style Tools menghormati privasi Anda.\n\n'
            'Data yang kami kumpulkan:\n'
            '• Nama dan email (untuk akun)\n'
            '• Data motor (untuk identifikasi)\n'
            '• Lokasi (untuk fitur live location)\n'
            '• Foto yang Anda unggah\n\n'
            'Data Anda aman dan hanya digunakan\n'
            'dalam lingkup aplikasi.\n\n'
            'Kami tidak membagikan data Anda\n'
            'kepada pihak ketiga.',
            style: TextStyle(color: _textLight, fontSize: 14),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout gagal: ${e.message ?? e.code}')),
      );
    } on SocketException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada koneksi internet.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout gagal: $e')));
    }
  }
}
