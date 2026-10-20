import 'package:flutter/material.dart';
import '../data/teks_data.dart';
import '../theme/app_theme.dart';

// Skala IMT 15-40 berwarna (kurang -> normal -> obesitas) dengan penanda posisi "Kamu: 17"
class SkalaImt extends StatelessWidget {
  final double imt;
  const SkalaImt({super.key, required this.imt});

  static const _batas = [15, 18, 25, 30, 40];

  @override
  Widget build(BuildContext context) {
    final pos = ((imt - 15) / 25).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (_, c) {
        final lebar = c.maxWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 30,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: (lebar * pos - 32).clamp(0, lebar - 64),
                    child: Container(
                      width: 64,
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        '${Teks.t('kamu')}: ${imt.round()}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 16,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      gradient: const LinearGradient(colors: [Warna.biru, Warna.hijau, Warna.kuning, Warna.merahTua], stops: [0, 0.3, 0.65, 1]),
                    ),
                  ),
                  Positioned(
                    left: lebar * pos - 7,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: Warna.status(_status(imt)), width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            // Angka batas diletakkan sesuai posisi sebenarnya di skala 15-40
            SizedBox(
              height: 14,
              child: Stack(
                children: [
                  for (final b in _batas)
                    Positioned(
                      left: (lebar * (b - 15) / 25 - 7).clamp(0, lebar - 14),
                      child: SizedBox(width: 14, child: Text('$b', textAlign: TextAlign.center, style: const TextStyle(fontSize: 9, color: Warna.abuTua))),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(Teks.t('kurang'), style: const TextStyle(fontSize: 10, color: Warna.abuTua, fontWeight: FontWeight.w600)),
                Text(Teks.t('status_normal'), style: const TextStyle(fontSize: 10, color: Warna.abuTua, fontWeight: FontWeight.w600)),
                Text(Teks.t('status_obesitas'), style: const TextStyle(fontSize: 10, color: Warna.abuTua, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        );
      },
    );
  }

  static String _status(double imt) => imt < 18.5 ? 'kurus' : (imt < 25 ? 'normal' : (imt < 30 ? 'berlebih' : 'obesitas'));
}
