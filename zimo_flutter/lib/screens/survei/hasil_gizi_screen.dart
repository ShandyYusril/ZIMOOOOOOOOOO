import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../models/survei_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bar_survei.dart';
import '../../widgets/kartu_perkembangan.dart';
import '../../widgets/skala_imt.dart';
import '../../widgets/tombol_lanjut.dart';

// Hasil status gizi (IMT). Kalau ada survei sebelumnya, tampil juga perkembangannya
class HasilGiziScreen extends StatelessWidget {
  final SurveiModel baru;
  final SurveiModel? lama;
  const HasilGiziScreen({super.key, required this.baru, this.lama});

  Widget _kartu(Widget isi, {Color garis = Warna.hijau}) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: garis, width: 2)),
    child: isi,
  );

  Widget _baris(String label, String nilai) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        SizedBox(width: 130, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
        const Text(':  ', style: TextStyle(fontWeight: FontWeight.w700)),
        Expanded(child: Text(nilai, style: const TextStyle(color: Warna.abuTua, fontSize: 13, fontWeight: FontWeight.w500))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final warna = Warna.status(baru.status);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            const BarSurvei(progres: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(Teks.t('hasil_status'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 6),
                      const Text('🌟', style: TextStyle(fontSize: 24)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _kartu(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkalaImt(imt: baru.imt),
                        const SizedBox(height: 10),
                        Text('${Teks.t('imt_lengkap')} : ${baru.imt}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      ],
                    ),
                  ),
                  _kartu(
                    Column(
                      children: [
                        _baris(Teks.t('jenis_kelamin'), Teks.t(baru.gender == 'L' ? 'laki' : 'perempuan')),
                        _baris(Teks.t('tingkat_aktivitas'), Teks.t(baru.aktivitas)),
                        _baris(Teks.t('usia'), '${baru.usia} ${Teks.t('tahun')}'),
                        _baris(Teks.t('berat_badan'), '${baru.berat.toStringAsFixed(baru.berat % 1 == 0 ? 0 : 1)} ${Teks.t('kilogram')}'),
                        _baris(Teks.t('tinggi_badan'), '${baru.tinggi} ${Teks.t('sentimeter')}'),
                      ],
                    ),
                  ),
                  _kartu(
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${Teks.t('status_imt')}: ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                            Text('${baru.imt.round()} ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: warna)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(6)),
                              child: Text(Teks.t('status_${baru.status}'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(Teks.t('pesan_${baru.status}'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.5)),
                      ],
                    ),
                  ),
                  if (lama != null) KartuPerkembangan(baru: baru, lama: lama!),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              // Survei pertama lanjut ke telur Zimo, survei ulang langsung kembali ke beranda
              child: TombolLanjut(onTap: () => context.go(lama == null ? '/telur' : '/home')),
            ),
          ],
        ),
      ),
    );
  }
}
