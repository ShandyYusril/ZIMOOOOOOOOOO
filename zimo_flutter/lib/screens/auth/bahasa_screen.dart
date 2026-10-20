import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../services/bahasa_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/pilihan_tombol.dart';

// Layar pertama kali dibuka: pilih bahasa Indonesia / English (bisa diganti lagi di Pengaturan)
class BahasaScreen extends StatelessWidget {
  const BahasaScreen({super.key});

  Future<void> _pilih(BuildContext context, String kode) async {
    await BahasaService.ganti(kode, segarkan: false);
    if (context.mounted) context.go(AuthService.sudahLogin ? '/home' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Pilih Bahasa', textAlign: TextAlign.center, style: AppTheme.judul(36)),
                Text(
                  'Choose Language',
                  textAlign: TextAlign.center,
                  style: AppTheme.judul(26, warna: Warna.hijau),
                ),
                const SizedBox(height: 12),
                Image.asset('assets/images/zimo_lambai.png', height: 190),
                const SizedBox(height: 24),
                PilihanTombol(
                  teks: 'Bahasa Indonesia',
                  dipilih: true,
                  depan: const Text('🇮🇩', style: TextStyle(fontSize: 22)),
                  onTap: () => _pilih(context, 'id'),
                ),
                const SizedBox(height: 14),
                PilihanTombol(
                  teks: 'English',
                  dipilih: false,
                  depan: const Text('🇬🇧', style: TextStyle(fontSize: 22)),
                  onTap: () => _pilih(context, 'en'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
