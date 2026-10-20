import 'package:flutter/material.dart';
import 'baju_painter.dart';

typedef PakaiBaju = ({String kode, String posisi});

// Karakter Zimo + baju/aksesori yang sedang dipakai (digambar kode di baju_painter.dart).
// gambar = nama file di assets/images
class ZimoKarakter extends StatelessWidget {
  final double tinggi;
  final String gambar;
  final List<PakaiBaju> baju;
  const ZimoKarakter({super.key, required this.tinggi, this.gambar = 'zimo_normal', this.baju = const []});

  // Urutan tumpukan: celana paling bawah, mulut/wajah paling atas
  static const _urutan = ['kaki', 'badan', 'tangan', 'tangan2', 'jari', 'kepala', 'wajah', 'mulut'];

  @override
  Widget build(BuildContext context) {
    final urut = [...baju]..sort((a, b) => _urutan.indexOf(a.posisi).compareTo(_urutan.indexOf(b.posisi)));
    return SizedBox(
      height: tinggi,
      child: AspectRatio(
        aspectRatio: BajuPainter.lebar / BajuPainter.tinggi,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/$gambar.png', fit: BoxFit.contain),
            CustomPaint(painter: BajuPainter(urut.map((b) => b.kode).toList())),
          ],
        ),
      ),
    );
  }
}

// Pratinjau satu item di toko: Zimo memakai item itu, diperbesar ke bagian yang relevan
class PratinjauBaju extends StatelessWidget {
  final String kode;
  final String posisi;
  const PratinjauBaju({super.key, required this.kode, required this.posisi});

  // kode -> (titik fokus x, y dalam pecahan gambar Zimo, perbesaran dibanding tinggi kotak)
  static const _fokus = {
    'kemeja': (0.5, 0.62, 1.15),
    'gaun': (0.5, 0.68, 1.15),
    'celana': (0.5, 0.86, 1.6),
    'kacamata': (0.5, 0.29, 2.4),
    'topi': (0.5, 0.0, 2.2),
    'tas': (0.1, 0.8, 2.4),
    'koper': (0.9, 0.83, 2.4),
    'cincin': (0.9, 0.7, 3.6),
    'lipstik': (0.5, 0.36, 3.4),
  };

  @override
  Widget build(BuildContext context) {
    final (fx, fy, zoom) = _fokus[kode] ?? (0.5, 0.5, 1.0);
    return LayoutBuilder(
      builder: (_, c) {
        final tinggi = c.maxHeight * zoom;
        final lebar = tinggi * BajuPainter.lebar / BajuPainter.tinggi;
        return ClipRect(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: c.maxWidth / 2 - fx * lebar,
                top: c.maxHeight / 2 - fy * tinggi,
                width: lebar,
                height: tinggi,
                child: ZimoKarakter(tinggi: tinggi, baju: [(kode: kode, posisi: posisi)]),
              ),
            ],
          ),
        );
      },
    );
  }
}
