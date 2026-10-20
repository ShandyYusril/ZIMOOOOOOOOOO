import 'package:flutter/material.dart';
import '../data/teks_data.dart';
import '../models/survei_model.dart';
import '../theme/app_theme.dart';

// Jarak IMT ke rentang normal (18.5 - 24.9). Makin kecil = makin baik
double jarakNormal(double imt) => imt < 18.5 ? 18.5 - imt : (imt > 24.9 ? imt - 24.9 : 0);

// Perbandingan survei sekarang dengan survei sebelumnya: berat, IMT, dan apakah gizi membaik
class KartuPerkembangan extends StatelessWidget {
  final SurveiModel baru;
  final SurveiModel lama;
  final Color latar;
  const KartuPerkembangan({super.key, required this.baru, required this.lama, this.latar = Colors.white});

  @override
  Widget build(BuildContext context) {
    final selisihBerat = baru.berat - lama.berat;
    final selisihImt = baru.imt - lama.imt;
    final jarakBaru = jarakNormal(baru.imt);
    final jarakLama = jarakNormal(lama.imt);
    final (kunci, ikon, warna) = jarakBaru < jarakLama - 0.05
        ? ('membaik', Icons.trending_up_rounded, Warna.hijau)
        : jarakBaru > jarakLama + 0.05
        ? ('memburuk', Icons.trending_down_rounded, Warna.merahTua)
        : (jarakBaru == 0 ? 'normal_tetap' : 'tetap', Icons.trending_flat_rounded, Warna.biru);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(20), border: Border.all(color: warna, width: 2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, color: warna, size: 30),
              const SizedBox(width: 8),
              Expanded(
                child: Text(Teks.t('perkembangan_$kunci'), style: TextStyle(color: warna, fontWeight: FontWeight.w800, fontSize: 16)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${Teks.t('dibanding')} ${lama.hariLalu - baru.hariLalu} ${Teks.t('hari_lalu')}',
            style: const TextStyle(fontSize: 11, color: Warna.abuTua, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _baris(Teks.t('berat_badan'), '${lama.berat.toStringAsFixed(1)} → ${baru.berat.toStringAsFixed(1)} kg', _tanda(selisihBerat, 'kg')),
          _baris(Teks.t('imt'), '${lama.imt} → ${baru.imt}', _tanda(selisihImt, '')),
          _baris(Teks.t('status_gizi'), '${Teks.t('status_${lama.status}')} → ${Teks.t('status_${baru.status}')}', ''),
        ],
      ),
    );
  }

  String _tanda(double selisih, String satuan) =>
      selisih.abs() < 0.05 ? '' : '(${selisih > 0 ? '+' : ''}${selisih.toStringAsFixed(1)}${satuan.isEmpty ? '' : ' $satuan'})';

  Widget _baris(String label, String nilai, String tanda) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
        Expanded(
          child: Text('$nilai $tanda', style: const TextStyle(fontSize: 12, color: Warna.abuTua, fontWeight: FontWeight.w500)),
        ),
      ],
    ),
  );
}
