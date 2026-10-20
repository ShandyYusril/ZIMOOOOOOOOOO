import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../models/beranda_model.dart';
import '../../services/beranda_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/hud_beranda.dart';
import '../../widgets/latar_bukit.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';
import '../../widgets/teks_timbul.dart';
import '../../widgets/zimo_karakter.dart';
import '../panel/cobain_panel.dart';
import '../panel/games_panel.dart';
import '../panel/imt_panel.dart';
import '../panel/informasi_panel.dart';
import '../panel/makan_panel.dart';
import '../panel/olahraga_panel.dart';
import '../panel/pengaturan_panel.dart';
import '../panel/quest_panel.dart';
import '../panel/toko_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MuatData<BerandaModel>(
        ambil: BerandaService.ambil,
        builder: (data, muatUlang) => _Beranda(data: data, muatUlang: muatUlang),
      ),
    );
  }
}

class _Beranda extends StatelessWidget {
  final BerandaModel data;
  final Future<void> Function() muatUlang;
  const _Beranda({required this.data, required this.muatUlang});

  // Buka panel, lalu muat ulang beranda (koin/asupan/baju mungkin berubah)
  Future<void> _buka(BuildContext context, Widget panel) async {
    await bukaPanel(context, panel);
    await muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    final tinggi = MediaQuery.sizeOf(context).height;
    return Stack(
      children: [
        Positioned.fill(child: LatarBukit(warna: data.latar)),
        SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: HudBeranda(data: data, onImt: () => _buka(context, ImtPanel(data: data))),
              ),
              Positioned(
                top: tinggi * 0.17,
                left: 0,
                right: 0,
                child: BouncyTap(
                  onTap: () => _buka(context, PengaturanPanel(data: data)),
                  child: Column(
                    children: [
                      TeksTimbul(Teks.t('haloo'), ukuran: 44),
                      TeksTimbul(data.user.namaKarakter, ukuran: 44),
                    ],
                  ),
                ),
              ),
              // Bayangan + karakter
              Positioned(
                top: tinggi * 0.36,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    ZimoKarakter(tinggi: tinggi * 0.34, baju: data.baju),
                    Transform.translate(
                      offset: const Offset(0, -12),
                      child: Container(
                        width: 150,
                        height: 22,
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(40)),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 12,
                top: tinggi * 0.37,
                child: Column(
                  children: [
                    _Sisi(ikon: Icons.assignment_rounded, label: Teks.t('quest'), onTap: () => _buka(context, const QuestPanel())),
                    _Sisi(ikon: Icons.checkroom_rounded, label: Teks.t('baju'), onTap: () => _buka(context, const TokoPanel(jenis: 'baju'))),
                    _Sisi(ikon: Icons.fitness_center_rounded, label: Teks.t('olahraga'), onTap: () => _buka(context, const OlahragaPanel())),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                top: tinggi * 0.37,
                child: Column(
                  children: [
                    _Sisi(ikon: Icons.storefront_rounded, label: Teks.t('toko'), onTap: () => _buka(context, const TokoPanel(jenis: 'latar'))),
                    _Sisi(ikon: Icons.menu_book_rounded, label: Teks.t('informasi'), onTap: () => _buka(context, const InformasiPanel())),
                    _Sisi(ikon: Icons.settings_rounded, label: Teks.t('pengaturan'), onTap: () => _buka(context, PengaturanPanel(data: data))),
                  ],
                ),
              ),
              if (data.perluSurvei)
                Positioned(left: 16, right: 16, bottom: 168, child: _BannerSurvei(data: data)),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: _Menu(
                        label: Teks.t('games'),
                        ikon: Icons.sports_esports_rounded,
                        warnaIkon: Warna.kuning,
                        latar: Warna.hijau,
                        onTap: () => _buka(context, const GamesPanel()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Menu(
                        label: Teks.t('makan'),
                        ikon: Icons.add_rounded,
                        warnaIkon: Warna.hijau,
                        latar: Colors.white,
                        onTap: () => _buka(context, MakanPanel(data: data)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Menu(
                        label: Teks.t('cobain'),
                        ikon: Icons.restaurant_rounded,
                        warnaIkon: Warna.emas,
                        latar: Warna.hijau,
                        onTap: () => _buka(context, const CobainPanel()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Tombol kecil di sisi karakter (Baju, Olahraga, Toko, Informasi, ...)
class _Sisi extends StatelessWidget {
  final IconData ikon;
  final String label;
  final VoidCallback onTap;
  const _Sisi({required this.ikon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BouncyTap(
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Icon(ikon, color: Warna.biru, size: 34),
              ),
              const SizedBox(height: 2),
              FittedBox(
                child: Text(
                label,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12, shadows: [Shadow(color: Colors.black54, blurRadius: 3)]),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// Kartu menu bawah (Games, Makan, Cobain)
class _Menu extends StatelessWidget {
  final String label;
  final IconData ikon;
  final Color warnaIkon;
  final Color latar;
  final VoidCallback onTap;
  const _Menu({required this.label, required this.ikon, required this.warnaIkon, required this.latar, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
        decoration: BoxDecoration(color: const Color(0xFF6F8465).withValues(alpha: 0.92), borderRadius: BorderRadius.circular(26)),
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(28)),
              child: Icon(ikon, color: warnaIkon, size: 46),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFF4F5E48), borderRadius: BorderRadius.circular(8)),
              child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
            ),
          ],
        ),
      ),
    );
  }
}

// Pengingat survei ulang tiap 2 minggu (interval dari server)
class _BannerSurvei extends StatelessWidget {
  final BerandaModel data;
  const _BannerSurvei({required this.data});

  @override
  Widget build(BuildContext context) {
    final belum = data.survei == null;
    return BouncyTap(
      onTap: () => belum ? context.go('/survei') : context.push('/survei', extra: data.survei),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Warna.kuning,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Warna.teks, width: 2),
        ),
        child: Row(
          children: [
            const Text('📋', style: TextStyle(fontSize: 26)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                belum ? Teks.t('banner_pertama') : Teks.t('banner_ulang', {'n': '${data.survei!.hariLalu}'}),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, height: 1.35),
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
