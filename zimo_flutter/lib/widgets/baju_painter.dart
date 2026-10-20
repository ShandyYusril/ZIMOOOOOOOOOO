import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Gambar baju/aksesori dengan kode, dipasang di atas gambar Zimo (assets/images/zimo_normal.png).
// Semua koordinat memakai ruang gambar Zimo 192 x 304: mata (72,88) & (118,88), mulut (95,108),
// badan x 34-160 y 150-262, tangan kiri (17,218) & kanan (174,218), kaki y 276-304
class BajuPainter extends CustomPainter {
  // Urutan gambar: bawah dulu supaya yang di atas menimpa
  final List<String> kode;
  BajuPainter(this.kode);

  static const lebar = 192.0;
  static const tinggi = 304.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / lebar);
    for (final k in kode) {
      _gambar[k]?.call(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BajuPainter old) => !listEquals(old.kode, kode);

  static final _gambar = <String, void Function(Canvas)>{
    'kemeja': _kemeja,
    'gaun': _gaun,
    'celana': _celana,
    'kacamata': _kacamata,
    'topi': _topi,
    'tas': _tas,
    'koper': _koper,
    'cincin': _cincin,
    'lipstik': _lipstik,
  };

  static const _hitam = Color(0xFF111111);

  static Paint _isi(Color warna) => Paint()..color = warna;

  static Paint _garis([double tebal = 4]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = tebal
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..color = _hitam;

  // Isi lalu garis tepi
  static void _bentuk(Canvas c, Path p, Color warna, [double tebal = 4]) {
    c.drawPath(p, _isi(warna));
    c.drawPath(p, _garis(tebal));
  }

  // Cermin kiri-kanan terhadap sumbu tengah tubuh (x = 95.5)
  static double _m(double x) => 191 - x;

  static void _kemeja(Canvas c) {
    const biru = Color(0xFF5BB8E8);
    Path lengan(bool kanan) {
      double x(double v) => kanan ? _m(v) : v;
      return Path()
        ..moveTo(x(42), 160)
        ..lineTo(x(14), 172)
        ..lineTo(x(5), 198)
        ..lineTo(x(31), 205)
        ..lineTo(x(40), 184)
        ..close();
    }

    final badan = Path()
      ..moveTo(40, 160)
      ..quadraticBezierTo(95, 184, 152, 160)
      ..lineTo(156, 254)
      ..quadraticBezierTo(95, 266, 35, 254)
      ..close();
    _bentuk(c, badan, biru);
    _bentuk(c, lengan(false), biru);
    _bentuk(c, lengan(true), biru);

    // Dasi, lalu kerah putih di atasnya
    _bentuk(
      c,
      Path()
        ..moveTo(91, 172)
        ..lineTo(100, 172)
        ..lineTo(103, 204)
        ..lineTo(95.5, 214)
        ..lineTo(88, 204)
        ..close(),
      const Color(0xFFF29B3A),
      3,
    );
    for (final kanan in [false, true]) {
      double x(double v) => kanan ? _m(v) : v;
      _bentuk(
        c,
        Path()
          ..moveTo(x(66), 155)
          ..lineTo(x(96), 160)
          ..lineTo(x(88), 184)
          ..close(),
        Colors.white,
        3,
      );
    }
    for (final y in [226.0, 242.0]) {
      c.drawCircle(Offset(95.5, y), 2.8, _isi(_hitam));
    }
  }

  static void _gaun(Canvas c) {
    const pink = Color(0xFFF48FB1);
    // Lengan pendek mengembang di bahu
    for (final kanan in [false, true]) {
      c.drawCircle(Offset(kanan ? _m(24) : 24, 182), 15, _isi(pink));
      c.drawCircle(Offset(kanan ? _m(24) : 24, 182), 15, _garis());
    }
    final rok = Path()
      ..moveTo(44, 160)
      ..quadraticBezierTo(95, 184, 147, 160)
      ..lineTo(142, 208)
      ..lineTo(176, 262)
      ..quadraticBezierTo(158, 276, 136, 266)
      ..quadraticBezierTo(116, 276, 96, 266)
      ..quadraticBezierTo(76, 276, 56, 266)
      ..quadraticBezierTo(34, 276, 16, 262)
      ..lineTo(50, 208)
      ..close();
    _bentuk(c, rok, pink);
    for (final t in [const Offset(60, 238), const Offset(84, 250), const Offset(108, 240), const Offset(132, 250), const Offset(40, 254), const Offset(152, 238), const Offset(96, 226)]) {
      c.drawCircle(t, 3.4, _isi(Colors.white));
    }
    final sabuk = RRect.fromLTRBR(48, 202, 143, 214, const Radius.circular(4));
    c.drawRRect(sabuk, _isi(const Color(0xFFEC407A)));
    c.drawRRect(sabuk, _garis(3));
  }

  static void _celana(Canvas c) {
    final p = Path()
      ..moveTo(32, 234)
      ..lineTo(160, 234)
      ..lineTo(156, 285)
      ..lineTo(100, 287)
      ..lineTo(98, 264)
      ..lineTo(93, 264)
      ..lineTo(91, 287)
      ..lineTo(36, 285)
      ..close();
    _bentuk(c, p, const Color(0xFF4F8FD6));
    // Lipatan bawah celana
    final lipat = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = Colors.white.withValues(alpha: 0.55);
    c.drawLine(const Offset(40, 277), const Offset(91, 278), lipat);
    c.drawLine(const Offset(101, 278), const Offset(155, 277), lipat);
    // Ikat pinggang + gesper
    final ikat = RRect.fromLTRBR(32, 232, 160, 246, const Radius.circular(3));
    c.drawRRect(ikat, _isi(const Color(0xFF2F66B0)));
    c.drawRRect(ikat, _garis(3));
    c.drawRRect(RRect.fromLTRBR(89, 234, 102, 244, const Radius.circular(2)), _isi(const Color(0xFFF4C91C)));
  }

  static void _kacamata(Canvas c) {
    final kiri = RRect.fromLTRBR(52, 74, 92, 103, const Radius.circular(11));
    final kanan = RRect.fromLTRBR(98, 74, 138, 103, const Radius.circular(11));
    // Gagang + jembatan dulu supaya lensa menimpa ujungnya
    c.drawLine(const Offset(52, 82), const Offset(34, 79), _garis(4.5));
    c.drawLine(const Offset(138, 82), const Offset(157, 79), _garis(4.5));
    c.drawLine(const Offset(92, 82), const Offset(98, 82), _garis(4.5));
    for (final r in [kiri, kanan]) {
      c.drawRRect(r, _isi(const Color(0xFF1F1F1F)));
      c.drawRRect(r, _garis(4.5));
      final kilau = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.5);
      c.drawLine(Offset(r.left + 9, r.top + 12), Offset(r.left + 17, r.top + 6), kilau);
    }
  }

  static void _topi(Canvas c) {
    const gelap = Color(0xFF2B2B2B);
    final brim = Rect.fromLTRB(43, 3, 148, 23);
    c.drawOval(brim, _isi(gelap));
    c.drawOval(brim, _garis());
    final puncak = RRect.fromLTRBAndCorners(68, -30, 123, 13, topLeft: const Radius.circular(8), topRight: const Radius.circular(8));
    c.drawRRect(puncak, _isi(gelap));
    c.drawRect(const Rect.fromLTRB(68, -1, 123, 11), _isi(const Color(0xFFE04545)));
    c.drawRRect(puncak, _garis());
    c.drawLine(const Offset(77, -22), const Offset(77, -6), Paint()..strokeWidth = 3..strokeCap = StrokeCap.round..color = Colors.white.withValues(alpha: 0.25));
  }

  // Tas tangan tergantung di tangan kiri
  static void _tas(Canvas c) {
    const teal = Color(0xFF1F90B3);
    final gagang = Rect.fromLTRB(5, 211, 30, 248);
    c.drawOval(gagang, _garis(7));
    c.drawOval(gagang, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFF176F8A));
    final badan = RRect.fromLTRBR(-8, 238, 42, 276, const Radius.circular(9));
    c.drawRRect(badan, _isi(teal));
    c.drawRRect(badan, _garis());
    c.drawLine(const Offset(-6, 253), const Offset(40, 253), _garis(2.5));
    c.drawCircle(const Offset(17, 253), 3.4, _isi(const Color(0xFFF4C91C)));
  }

  // Tas kerja di tangan kanan
  static void _koper(Canvas c) {
    final gagang = RRect.fromLTRBR(164, 228, 184, 244, const Radius.circular(5));
    c.drawRRect(gagang, _garis(6));
    c.drawRRect(gagang, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = const Color(0xFF6B4228));
    final badan = RRect.fromLTRBR(150, 240, 198, 280, const Radius.circular(6));
    c.drawRRect(badan, _isi(const Color(0xFF94613F)));
    c.drawRRect(badan, _garis());
    c.drawLine(const Offset(152, 256), const Offset(196, 256), _garis(2.5));
    c.drawRRect(RRect.fromLTRBR(169, 251, 181, 261, const Radius.circular(2)), _isi(const Color(0xFFF4C91C)));
  }

  // Cincin di jari tangan kanan, permata di atasnya
  static void _cincin(Canvas c) {
    final cincin = Rect.fromLTRB(165.5, 209, 181.5, 220);
    c.drawOval(cincin, _garis(6.5));
    c.drawOval(cincin, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFF4C91C));
    final permata = Path()
      ..moveTo(173.5, 198)
      ..lineTo(180, 205)
      ..lineTo(173.5, 212)
      ..lineTo(167, 205)
      ..close();
    _bentuk(c, permata, const Color(0xFF7DE3F4), 2.5);
  }

  // Bibir merah menutupi senyum Zimo
  static void _lipstik(Canvas c) {
    final bibir = Path()
      ..moveTo(80, 102)
      ..quadraticBezierTo(95, 126, 110, 102)
      ..quadraticBezierTo(95, 111, 80, 102)
      ..close();
    _bentuk(c, bibir, const Color(0xFFE8325A), 3);
    c.drawOval(const Rect.fromLTRB(96, 108, 103, 111.5), _isi(Colors.white.withValues(alpha: 0.7)));
  }
}
