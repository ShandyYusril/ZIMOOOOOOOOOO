import 'package:flutter/material.dart';

class Warna {
  static const hijau = Color(0xFF8BAE36);
  static const hijauTua = Color(0xFF6B8A24);
  static const limau = Color(0xFFC6E37F);
  static const krem = Color(0xFFFEFBEC);
  static const biru = Color(0xFF24A5C3);
  static const kuning = Color(0xFFFFE600);
  static const emas = Color(0xFFF4C91C);
  static const merah = Color(0xFFF2444A);
  static const merahTua = Color(0xFFB43131);
  static const oranye = Color(0xFFF5820D);
  static const pink = Color(0xFFF29CC0);
  static const abu = Color(0xFFC2C2C2);
  static const abuTua = Color(0xFF7A7A7A);
  static const panelImt = Color(0xFFE3D37F);
  static const teks = Color(0xFF111111);

  // "#F6A04D" -> Color
  static Color hex(String kode) => Color(int.parse('FF${kode.replaceAll('#', '')}', radix: 16));

  static Color status(String status) => switch (status) {
    'kurus' => biru,
    'normal' => hijau,
    'berlebih' => const Color(0xFFE59A12),
    _ => merahTua,
  };
}

class AppTheme {
  static ThemeData get tema {
    final dasar = ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: ColorScheme.fromSeed(seedColor: Warna.hijau, primary: Warna.hijau, surface: Warna.krem),
      scaffoldBackgroundColor: Warna.krem,
    );
    return dasar.copyWith(
      textTheme: dasar.textTheme.apply(bodyColor: Warna.teks, displayColor: Warna.teks),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Warna.hijau,
          foregroundColor: Colors.white,
          minimumSize: const Size(140, 48),
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }

  // Judul tebal bergaya game (Lilita One)
  static TextStyle judul(double ukuran, {Color warna = Warna.hijauTua}) =>
      TextStyle(fontFamily: 'LilitaOne', fontSize: ukuran, color: warna, height: 1.15);
}
