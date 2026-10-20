import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../models/beranda_model.dart';
import '../../models/survei_model.dart';
import '../../services/survei_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/kartu_perkembangan.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';

// Indeks Massa Tubuh: kondisi terakhir, kebutuhan gizi, grafik perkembangan IMT, tombol survei ulang
class ImtPanel extends StatelessWidget {
  final BerandaModel data;
  const ImtPanel({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final s = data.survei;
    return PanelKerangka(
      warna: Warna.panelImt,
      warnaLencana: Warna.biru,
      warnaLabel: Warna.hijauTua,
      warnaTeksLabel: Colors.white,
      warnaPanah: Warna.biru,
      ikon: Icons.monitor_weight_rounded,
      judul: Teks.t('imt_judul'),
      child: s == null
          ? Center(child: Text(Teks.t('belum_survei')))
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
              children: [
                _kartuUtama(s),
                const SizedBox(height: 14),
                MuatData<List<SurveiModel>>(
                  ambil: SurveiService.riwayat,
                  builder: (riwayat, _) => _perkembangan(riwayat),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Column(
                    children: [
                      if (!data.perluSurvei)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            Teks.t('survei_berikutnya', {'n': '${data.intervalSurvei - s.hariLalu}'}),
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context.push('/survei', extra: s);
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: data.perluSurvei ? Warna.hijau : Warna.biru),
                        child: Text(Teks.t('isi_survei_ulang')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _kartuUtama(SurveiModel s) {
    Widget baris(String label, String nilai, {Widget? isi}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(color: Warna.hijauTua, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          const Text(':  ', style: TextStyle(fontWeight: FontWeight.w700)),
          isi ?? Text(nilai, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ],
      ),
    );
    final k = s.kebutuhan;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: Warna.kuning,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Warna.biru, width: 3),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/zimo_normal.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Text('Zimo', style: AppTheme.judul(48)),
            ],
          ),
          const SizedBox(height: 12),
          baris(Teks.t('umur'), '${s.usia} ${Teks.t('tahun')}'),
          baris(Teks.t('tinggi'), '${s.tinggi} cm'),
          baris(Teks.t('berat_label'), '${s.berat.toStringAsFixed(s.berat % 1 == 0 ? 0 : 1)} kg'),
          baris(Teks.t('ideal'), '${s.ideal} kg'),
          baris(Teks.t('imt'), '${s.imt}'),
          baris(
            Teks.t('status_gizi'),
            '',
            isi: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(color: Warna.status(s.status), borderRadius: BorderRadius.circular(6)),
              child: Text(
                Teks.t('status_${s.status}'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFF00708F), borderRadius: BorderRadius.circular(6)),
            child: Text(
              Teks.t('kebutuhan_diet'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
          const SizedBox(height: 6),
          for (final (label, nilai) in [
            (Teks.t('energi'), k.energi),
            (Teks.t('protein'), k.protein),
            (Teks.t('lemak'), k.lemak),
            (Teks.t('karbo'), k.karbo),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Text(
                    '•  ',
                    style: TextStyle(color: Color(0xFF00708F), fontWeight: FontWeight.w900),
                  ),
                  SizedBox(
                    width: 104,
                    child: Text(
                      label,
                      style: const TextStyle(color: Color(0xFF00708F), fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                  Text('$nilai', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // riwayat: terbaru dulu. Grafik IMT dari yang terlama ke terbaru + perbandingan 2 survei terakhir
  Widget _perkembangan(List<SurveiModel> riwayat) {
    if (riwayat.length < 2) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(20)),
        child: Text(
          Teks.t('belum_ada_perkembangan'),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Teks.t('grafik_imt'),
          style: const TextStyle(color: Warna.hijauTua, fontWeight: FontWeight.w800, fontSize: 14),
        ),
        const SizedBox(height: 6),
        Container(
          height: 150,
          padding: const EdgeInsets.fromLTRB(8, 12, 12, 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: CustomPaint(painter: _GrafikImt(riwayat.reversed.toList()), size: Size.infinite),
        ),
        const SizedBox(height: 12),
        KartuPerkembangan(baru: riwayat[0], lama: riwayat[1]),
      ],
    );
  }
}

// Garis IMT dengan pita hijau di rentang normal (18.5 - 24.9)
class _GrafikImt extends CustomPainter {
  final List<SurveiModel> data;
  _GrafikImt(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final nilai = data.map((d) => d.imt).toList();
    final bawah = (nilai.reduce((a, b) => a < b ? a : b) - 2).clamp(10, 18.0);
    final atas = (nilai.reduce((a, b) => a > b ? a : b) + 2).clamp(26.0, 45);
    double y(double v) => size.height - (v - bawah) / (atas - bawah) * size.height;
    double x(int i) => data.length == 1 ? size.width / 2 : i / (data.length - 1) * size.width;

    canvas.drawRect(
      Rect.fromLTRB(0, y(24.9), size.width, y(18.5)),
      Paint()..color = Warna.hijau.withValues(alpha: 0.18),
    );
    final garis = Path();
    for (var i = 0; i < data.length; i++) {
      i == 0 ? garis.moveTo(x(i), y(nilai[i])) : garis.lineTo(x(i), y(nilai[i]));
    }
    canvas.drawPath(
      garis,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Warna.biru
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < data.length; i++) {
      canvas.drawCircle(Offset(x(i), y(nilai[i])), 5, Paint()..color = Warna.status(data[i].status));
      final label = TextPainter(
        text: TextSpan(
          text: '${nilai[i]}',
          style: const TextStyle(color: Warna.teks, fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Poppins'),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = (x(i) - label.width / 2).clamp(0, size.width - label.width);
      label.paint(canvas, Offset(dx.toDouble(), (y(nilai[i]) - 18).clamp(0, size.height - 12)));
    }
  }

  @override
  bool shouldRepaint(_GrafikImt old) => old.data != data;
}
