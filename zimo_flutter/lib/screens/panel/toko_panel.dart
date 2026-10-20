import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/aktivitas_model.dart';
import '../../services/auth_service.dart';
import '../../services/toko_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/hud_beranda.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';
import '../../widgets/zimo_karakter.dart';

// Toko latar belakang (jenis 'latar') dan Baju/aksesori (jenis 'baju'), dibayar dengan koin
class TokoPanel extends StatelessWidget {
  final String jenis;
  const TokoPanel({super.key, required this.jenis});

  bool get _baju => jenis == 'baju';

  @override
  Widget build(BuildContext context) {
    return PanelKerangka(
      warna: Warna.hijau,
      warnaLencana: Warna.kuning,
      warnaIkon: Warna.biru,
      warnaLabel: Warna.biru,
      warnaTeksLabel: Colors.white,
      ikon: _baju ? Icons.checkroom_rounded : Icons.storefront_rounded,
      judul: Teks.t(_baju ? 'baju' : 'toko'),
      child: MuatData<List<ItemToko>>(
        ambil: () => TokoService.daftar(jenis),
        warnaLoading: Colors.white,
        builder: (daftar, muatUlang) => GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 10,
            childAspectRatio: 0.72,
          ),
          itemCount: daftar.length,
          itemBuilder: (_, i) => _KartuItem(item: daftar[i], onUbah: muatUlang),
        ),
      ),
    );
  }
}

class _KartuItem extends StatelessWidget {
  final ItemToko item;
  final Future<void> Function() onUbah;
  const _KartuItem({required this.item, required this.onUbah});

  void _pesan(BuildContext context, String teks) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _ketuk(BuildContext context) async {
    if (item.dimiliki) {
      final error = await TokoService.pakai(item.id, !item.dipakai);
      if (error != null && context.mounted) _pesan(context, error);
      return onUbah();
    }
    final beli = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item.nama),
        content: Text(
          Teks.t('konfirmasi_beli', {'h': formatKoin(item.harga), 'k': formatKoin(AuthService.user?.koin ?? 0)}),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(Teks.t('batal'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(Teks.t('beli'))),
        ],
      ),
    );
    if (beli != true || !context.mounted) return;
    final error = await TokoService.beli(item.id);
    if (!context.mounted) return;
    if (error != null) return _pesan(context, error == 'Koin tidak cukup' ? Teks.t('koin_kurang') : error);
    await TokoService.pakai(item.id, true);
    await onUbah();
  }

  @override
  Widget build(BuildContext context) {
    final latar = item.jenis == 'latar';
    final warna = latar ? item.warna.split(',').map(Warna.hex).toList() : null;
    return BouncyTap(
      onTap: () => _ketuk(context),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF76942E),
                gradient: warna == null
                    ? null
                    : LinearGradient(colors: warna, begin: Alignment.topCenter, end: Alignment.bottomCenter),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: item.dipakai ? Warna.kuning : Colors.white, width: item.dipakai ? 4 : 3),
              ),
              child: latar
                  ? const Align(
                      alignment: Alignment.bottomCenter,
                      child: Icon(Icons.terrain_rounded, color: Colors.white70, size: 54),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: PratinjauBaju(kode: item.kode, posisi: item.posisi),
                    ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.nama,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
          ),
          item.dimiliki
              ? Text(
                  Teks.t(item.dipakai ? 'dipakai' : 'dimiliki'),
                  style: TextStyle(
                    color: item.dipakai ? Warna.kuning : Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monetization_on_rounded, color: Warna.kuning, size: 14),
                    const SizedBox(width: 2),
                    Text(
                      formatKoin(item.harga),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
