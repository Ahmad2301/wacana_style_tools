import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/providers.dart';
import '../../../providers/user_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const Color _accent = Color(0xFFE53935);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFFF5F5F5);
  static const Color _textDark = Color(0xFF212121);
  static const Color _textLight = Color(0xFF757575);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _motorController = TextEditingController();
  final _communityController = TextEditingController();
  final _bioController = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _motorController.dispose();
    _communityController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showSnackBar('Logout gagal: ${e.message ?? e.code}');
    } on SocketException {
      if (!mounted) return;
      _showSnackBar('Tidak ada koneksi internet.');
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Logout gagal: ${e.toString()}');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userDocProvider);

    return userAsync.when(
      data: (u) {
        if (u == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off_rounded, size: 64, color: _textLight),
                SizedBox(height: 16),
                Text(
                  'Profil tidak ditemukan',
                  style: TextStyle(color: _textLight),
                ),
              ],
            ),
          );
        }

        // Initialize controllers with current values
        _nameController.text = u.name;
        _phoneController.text = u.phone;
        _motorController.text = u.motorcycle;
        _communityController.text = u.community;
        _bioController.text = u.bio;

        return Scaffold(
          backgroundColor: _white,
          appBar: AppBar(
            backgroundColor: _white,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: const Text(
              'Profil',
              style: TextStyle(fontWeight: FontWeight.bold, color: _textDark),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: _accent),
                onPressed: _handleLogout,
                tooltip: 'Logout',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Avatar Section
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: _grey,
                          backgroundImage:
                              u.photoUrl.isNotEmpty &&
                                  u.photoUrl != 'default_avatar'
                              ? NetworkImage(u.photoUrl)
                              : null,
                          child:
                              u.photoUrl.isEmpty ||
                                  u.photoUrl == 'default_avatar'
                              ? const Icon(
                                  Icons.person_rounded,
                                  size: 50,
                                  color: _textLight,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: _accent,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 18,
                              color: _white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Info Cards
                  _buildInfoCard('Email', u.email, Icons.email_outlined),
                  const SizedBox(height: 12),
                  _buildInfoCard('UID', u.uid, Icons.fingerprint),
                  const SizedBox(height: 12),
                  _buildInfoCard('Role', u.role, Icons.badge_outlined),
                  const SizedBox(height: 24),

                  // Editable Fields
                  _buildSectionTitle('Informasi Profil'),
                  const SizedBox(height: 16),

                  _buildEditableField(
                    label: 'Nama Lengkap',
                    controller: _nameController,
                    icon: Icons.person_outline,
                    validator: (v) {
                      if (v?.trim().isEmpty ?? true) return 'Nama wajib diisi';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildEditableField(
                    label: 'Nomor HP',
                    controller: _phoneController,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (v) {
                      if (v?.trim().isEmpty ?? true)
                        return 'Nomor HP wajib diisi';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildEditableField(
                    label: 'Motor',
                    controller: _motorController,
                    icon: Icons.motorcycle_outlined,
                    validator: (v) {
                      if (v?.trim().isEmpty ?? true) return 'Motor wajib diisi';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildEditableField(
                    label: 'Komunitas',
                    controller: _communityController,
                    icon: Icons.groups_outlined,
                    validator: (v) {
                      if (v?.trim().isEmpty ?? true) {
                        return 'Komunitas wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildEditableField(
                    label: 'Bio',
                    controller: _bioController,
                    icon: Icons.info_outline,
                    maxLines: 3,
                    validator: (v) {
                      if (v?.trim().isEmpty ?? true) return 'Bio wajib diisi';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: _white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _saving
                          ? null
                          : () async {
                              final ok =
                                  _formKey.currentState?.validate() ?? false;
                              if (!ok) return;

                              setState(() => _saving = true);
                              try {
                                final repo = ref.read(userRepositoryProvider);
                                await repo.updateProfile(
                                  uid: u.uid,
                                  name: _nameController.text.trim(),
                                  phone: _phoneController.text.trim(),
                                  motorcycle: _motorController.text.trim(),
                                  community: _communityController.text.trim(),
                                  bio: _bioController.text.trim(),
                                );

                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: Colors.green,
                                    content: Text('Profil berhasil diperbarui'),
                                  ),
                                );
                              } catch (e) {
                                if (!mounted) return;
                                _showSnackBar('Gagal menyimpan: $e');
                              } finally {
                                if (mounted) {
                                  setState(() => _saving = false);
                                }
                              }
                            },
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _white,
                                ),
                              ),
                            )
                          : const Text(
                              'Simpan',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _grey,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: _accent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _textLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: _textDark,
      ),
    );
  }

  Widget _buildEditableField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _grey,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: _textDark, fontSize: 15),
        decoration: InputDecoration(
          border: InputBorder.none,
          labelText: label,
          labelStyle: const TextStyle(color: _textLight),
          prefixIcon: Icon(icon, color: _accent, size: 22),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}
