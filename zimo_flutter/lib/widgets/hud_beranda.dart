import 'package:flutter/material.dart';
import '../data/teks_data.dart';
import '../models/beranda_model.dart';
import '../theme/app_theme.dart';
import 'bouncy_tap.dart';

// 20000 -> "20.000"
String formatKoin(int nilai) =>
    nilai.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');

// Bar status di atas beranda: koin + status IMT, lalu bar Lemak/Karbo/Energi/Protein hari ini
class HudBeranda extends StatelessWidget {
  final BerandaModel data;
  final VoidCallback onImt;
  const HudBeranda({super.key, required this.data, required this.onImt});

  @override
  Widget build(BuildContext context) {
    final k = data.survei?.kebutuhan;
    final a = data.asupan;
    double rasio(double nilai, int? target) => target == null || target == 0 ? 0 : nilai / target;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                _pil(
                  Row(
                    children: [
                      const SizedBox(width: 38),
                      Text(formatKoin(data.user.koin), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                    ],
                  ),
                  depan: _koin(),
                ),
                const SizedBox(height: 8),
                _bar('L', Warna.merah, rasio(a.lemak, k?.lemak), kiri: true),
                const SizedBox(height: 8),
                _bar('K', Warna.oranye, rasio(a.karbo, k?.karbo), kiri: true),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              children: [
                BouncyTap(
                  onTap: onImt,
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.only(left: 14),
                    decoration: BoxDecoration(color: Warna.biru, borderRadius: BorderRadius.circular(17)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            data.survei == null ? '-' : Teks.t('status_${data.survei!.status}'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: Warna.hijauTua, borderRadius: BorderRadius.circular(17)),
                          child: Text(Teks.t('imt'), style: AppTheme.judul(18, warna: Warna.kuning)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _bar('E', Warna.kuning, rasio(a.energi, k?.energi), kiri: false),
                const SizedBox(height: 8),
                _bar('P', Warna.pink, rasio(a.protein, k?.protein), kiri: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _koin() => Container(
    width: 38,
    height: 38,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Warna.hijauTua,
      border: Border.all(color: Warna.kuning, width: 3),
    ),
    child: Text('Z', style: AppTheme.judul(22, warna: Warna.kuning)),
  );

  // Pil biru dengan lencana di kiri
  Widget _pil(Widget isi, {required Widget depan}) => SizedBox(
    height: 38,
    child: Stack(
      alignment: Alignment.centerLeft,
      children: [
        Container(
          height: 28,
          margin: const EdgeInsets.only(left: 12),
          decoration: BoxDecoration(color: Warna.biru, borderRadius: BorderRadius.circular(14)),
          child: isi,
        ),
        depan,
      ],
    ),
  );

  Widget _bar(String huruf, Color warna, double isi, {required bool kiri}) {
    final lencana = Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Warna.hijauTua),
      child: Text(huruf, style: AppTheme.judul(15, warna: warna)),
    );
    final lintasan = Expanded(
      child: Container(
        height: 14,
        decoration: BoxDecoration(
          color: const Color(0xFF8A8A80),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: Warna.teks, width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Align(
            alignment: kiri ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(widthFactor: isi.clamp(0.0, 1.0), heightFactor: 1, child: ColoredBox(color: warna)),
          ),
        ),
      ),
    );
    return Row(children: kiri ? [lencana, const SizedBox(width: 4), lintasan] : [lintasan, const SizedBox(width: 4), lencana]);
  }
}
