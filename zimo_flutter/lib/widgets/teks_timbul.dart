import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Teks judul bergaya game: isi putih dengan garis tepi tebal (seperti "Haloo Zimo")
class TeksTimbul extends StatelessWidget {
  final String teks;
  final double ukuran;
  final Color isi;
  final Color garis;
  const TeksTimbul(this.teks, {super.key, this.ukuran = 40, this.isi = Colors.white, this.garis = Warna.teks});

  @override
  Widget build(BuildContext context) {
    final dasar = AppTheme.judul(ukuran, warna: isi);
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          teks,
          textAlign: TextAlign.center,
          style: dasar.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = ukuran * 0.2
              ..strokeJoin = StrokeJoin.round
              ..color = garis,
          ),
        ),
        Text(teks, textAlign: TextAlign.center, style: dasar),
      ],
    );
  }
}
