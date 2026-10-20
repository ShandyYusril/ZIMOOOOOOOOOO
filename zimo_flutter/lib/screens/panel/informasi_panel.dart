import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/aktivitas_model.dart';
import '../../services/aktivitas_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';

// Kumpulan fakta & hoaks gizi. Ketuk kartu, tebak Fakta atau Hoaks, lalu baca penjelasannya
class InformasiPanel extends StatefulWidget {
  const InformasiPanel({super.key});

  @override
  State<InformasiPanel> createState() => _InformasiPanelState();
}

class _InformasiPanelState extends State<InformasiPanel> {
  Informasi? _buka;
  bool? _tebakan;

  @override
  Widget build(BuildContext context) {
    return PanelKerangka(
      warna: Warna.hijau,
      warnaLencana: Warna.kuning,
      warnaIkon: Warna.biru,
      warnaLabel: Warna.biru,
      warnaTeksLabel: Colors.white,
      ikon: Icons.menu_book_rounded,
      judul: Teks.t('informasi'),
      child: _buka == null
          ? MuatData<List<Informasi>>(
              ambil: AktivitasService.daftarInformasi,
              warnaLoading: Colors.white,
              builder: (daftar, _) => GridView.builder(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                ),
                itemCount: daftar.length,
                itemBuilder: (_, i) => BouncyTap(
                  onTap: () => setState(() {
                    _buka = daftar[i];
                    _tebakan = null;
                  }),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                          child: Center(child: Text(daftar[i].ikon, style: const TextStyle(fontSize: 52))),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        daftar[i].judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : _detail(_buka!),
    );
  }

  Widget _detail(Informasi i) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        Text(
          i.judul,
          textAlign: _tebakan == null ? TextAlign.center : TextAlign.start,
          style: AppTheme.judul(_tebakan == null ? 24 : 22, warna: Colors.white),
        ),
        const SizedBox(height: 24),
        if (_tebakan == null) ...[
          Text(
            Teks.t('tebak'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _pilih(true, Teks.t('fakta'), const Color(0xFF3FA2FF))),
              const SizedBox(width: 16),
              Expanded(child: _pilih(false, Teks.t('hoaks'), const Color(0xFFFF4D4D))),
            ],
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: i.fakta ? const Color(0xFF3FA2FF) : const Color(0xFFFF4D4D),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${Teks.t(_tebakan == i.fakta ? 'tebakan_benar' : 'tebakan_salah')}  ·  ${Teks.t(i.fakta ? 'fakta' : 'hoaks')}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 14),
          Text(i.isi, style: const TextStyle(fontSize: 13.5, height: 1.6, fontWeight: FontWeight.w500)),
          const SizedBox(height: 18),
          TextButton(
            onPressed: () => setState(() => _buka = null),
            child: Text(
              Teks.t('kembali_daftar'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ],
    );
  }

  Widget _pilih(bool fakta, String label, Color warna) => BouncyTap(
    onTap: () => setState(() => _tebakan = fakta),
    child: Container(
      height: 150,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Text(label, style: AppTheme.judul(30, warna: Colors.white)),
    ),
  );
}
