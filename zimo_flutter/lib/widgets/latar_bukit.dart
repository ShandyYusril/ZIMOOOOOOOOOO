import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Latar beranda: langit (krem atau gradasi dari toko) + bukit dengan garis tepi
class LatarBukit extends StatelessWidget {
  final List<Color>? warna;
  const LatarBukit({super.key, this.warna});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BukitPainter(warna), size: Size.infinite);
  }
}

class _BukitPainter extends CustomPainter {
  final List<Color>? warna;
  _BukitPainter(this.warna);

  @override
  void paint(Canvas canvas, Size size) {
    final kotak = Offset.zero & size;
    final langit = warna == null
        ? const LinearGradient(colors: [Warna.krem, Warna.krem])
        : LinearGradient(colors: warna!, begin: Alignment.topCenter, end: Alignment.bottomCenter);
    canvas.drawRect(kotak, Paint()..shader = langit.createShader(kotak));

    final y = size.height * 0.34;
    final bukit = Path()
      ..moveTo(0, y + 30)
      ..cubicTo(size.width * 0.2, y - 6, size.width * 0.45, y + 10, size.width * 0.6, y + 28)
      ..cubicTo(size.width * 0.78, y + 48, size.width * 0.9, y + 8, size.width, y - 4)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bukit, Paint()..color = warna == null ? const Color(0xFF96AF86) : Colors.black.withValues(alpha: 0.2));
    canvas.drawPath(
      bukit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Warna.teks,
    );
  }

  @override
  bool shouldRepaint(_BukitPainter old) => old.warna != warna;
}
