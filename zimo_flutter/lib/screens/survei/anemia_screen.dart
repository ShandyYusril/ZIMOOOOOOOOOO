import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../models/survei_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bar_survei.dart';
import '../../widgets/tombol_lanjut.dart';

// Hasil risiko anemia dari jawaban survei
class AnemiaScreen extends StatelessWidget {
  final SurveiModel baru;
  final SurveiModel? lama;
  const AnemiaScreen({super.key, required this.baru, this.lama});

  @override
  Widget build(BuildContext context) {
    final risiko = baru.risikoAnemia;
    final warna = risiko ? Warna.merahTua : Warna.hijauTua;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            const BarSurvei(progres: 1),
            const SizedBox(height: 28),
            Text(Teks.t('resiko_anemia'), style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w700)),
            Expanded(
              child: Center(
                child: Image.asset(risiko ? 'assets/images/zimo_sedih.png' : 'assets/images/zimo_semangat.png', height: 280)
                    .animate()
                    .scale(duration: 600.ms, curve: Curves.elasticOut),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Warna.hijau, width: 2),
              ),
              child: Text.rich(
                textAlign: TextAlign.center,
                TextSpan(
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.6),
                  children: [
                    TextSpan(text: '${Teks.t('anemia_awal')} '),
                    TextSpan(
                      text: ' ${Teks.t(risiko ? 'anemia_berisiko' : 'anemia_aman')} ',
                      style: TextStyle(color: Colors.white, backgroundColor: warna),
                    ),
                    TextSpan(text: ' ${Teks.t(risiko ? 'anemia_saran_ya' : 'anemia_saran_tidak')}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TombolLanjut(onTap: () => context.go('/survei/hasil', extra: (baru: baru, lama: lama))),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
