import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/grocery_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/custom_button.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;
  final AuthService auth;
  final GroceryService service;
  final ValueChanged<UserModel> onUpdate;
  final VoidCallback logout;
  const ProfileScreen({
    required this.user,
    required this.auth,
    required this.service,
    required this.onUpdate,
    required this.logout,
    super.key,
  });

  Future<void> edit(BuildContext context) async {
    final updated = await Navigator.push<UserModel>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(user: user, auth: auth),
      ),
    );
    if (updated != null && context.mounted) {
      onUpdate(updated);
      message(context, 'Profil berhasil diperbarui');
    }
  }

  Widget stat(int value, String label) => Expanded(
    child: Column(
      children: [
        Text('$value', style: heading.copyWith(color: AppColors.purple)),
        Text(
          label,
          style: secondary.copyWith(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
  Widget menu(String title, IconData icon, VoidCallback tap) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: AppColors.purple),
    title: Text(title, style: strong),
    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.purple),
    onTap: tap,
  );

  @override
  Widget build(BuildContext context) {
    final initials = user.fullName
        .split(RegExp(r'\s+'))
        .take(2)
        .map((s) => s.characters.first.toUpperCase())
        .join();
    final items = service.items;
    final done = purchasedCount(items);
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: ListView(
        padding: pad,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 53,
                  backgroundColor: AppColors.light,
                  child: Text(
                    initials,
                    style: heading.copyWith(
                      fontSize: 34,
                      color: AppColors.purple,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: IconButton.filled(
                    tooltip: 'Ubah profil',
                    onPressed: () => edit(context),
                    icon: const Icon(Icons.edit_outlined, size: 19),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(user.fullName, style: heading, textAlign: TextAlign.center),
          const SizedBox(height: 5),
          Text(user.email, style: secondary, textAlign: TextAlign.center),
          const SizedBox(height: 26),
          Container(
            decoration: panel(color: AppColors.background),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    stat(items.length, 'Total barang'),
                    stat(done, 'Sudah dibeli'),
                    stat(items.length - done, 'Belum dibeli'),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(),
                ),
                const Text('Total Perkiraan Biaya', style: secondary),
                const SizedBox(height: 4),
                Text(
                  rupiah(totalCost(items)),
                  style: heading.copyWith(fontSize: 22),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          menu(
            'Edit Profil',
            Icons.person_outline_rounded,
            () => edit(context),
          ),
          const Divider(),
          menu(
            'Tentang Aplikasi',
            Icons.info_outline_rounded,
            () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                icon: Image.asset('assets/icons/logo.png', height: 54),
                title: const Text('Grocery List'),
                content: const Text(
                  'Versi 1.0.0\n\nCatat kebutuhan, rencanakan jadwal belanja, dan hitung perkiraan biaya secara offline.',
                  textAlign: TextAlign.center,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          const SizedBox(height: 26),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.red,
              side: const BorderSide(color: AppColors.line),
              minimumSize: const Size(0, 52),
            ),
            onPressed: () async {
              if (await confirm(
                    context,
                    'Keluar?',
                    'Apakah kamu yakin ingin keluar dari akun ini?',
                    'Keluar',
                  ) &&
                  context.mounted) {
                logout();
              }
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
