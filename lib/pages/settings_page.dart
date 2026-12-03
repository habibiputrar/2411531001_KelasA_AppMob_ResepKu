import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/widgets/storage_action.dart';
import 'package:resepku/widgets/clear_favorites_dialog.dart';
import 'package:resepku/services/auth_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final favorites = context.watch<FavoriteProvider>();
    final auth = context.read<AuthService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode gelap'),
            value: settings.isDark,
            onChanged: (value) =>
                storageAction(context, () => settings.setDark(value)),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.grid_view),
            title: const Text('Tampilan grid'),
            subtitle: const Text('Daftar resep ditampilkan dalam dua kolom'),
            value: settings.isGrid,
            onChanged: (value) =>
                storageAction(context, () => settings.setGrid(value)),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Hapus semua favorit'),
            subtitle: Text('${favorites.count} resep tersimpan'),
            enabled: favorites.count > 0,
            onTap: () => confirmClearFavorites(context),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Pengaturan tersimpan di HP'),
            subtitle: Text('Pilihan tetap ada walaupun aplikasi ditutup.'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: Text(auth.currentEmail ?? '-'),
            subtitle: const Text('Akun yang sedang masuk'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.of(context).popUntil((route) => route.isFirst);
              try {
                await auth.signOut();
              } catch (_) {
                if (messenger.mounted) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Gagal keluar. Silakan coba lagi.'),
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
