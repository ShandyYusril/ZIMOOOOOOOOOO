import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

// Bahasa aplikasi: 'id' atau 'en'. sudahPilih = false berarti pertama kali dibuka (tampilkan layar pilih bahasa)
class BahasaService {
  static String kode = 'id';
  static bool sudahPilih = false;

  // Naik tiap bahasa diganti dan UI perlu dibangun ulang (didengar main.dart)
  static final versi = ValueNotifier<int>(0);

  static bool get indo => kode == 'id';

  static Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    final tersimpan = prefs.getString(AppConfig.kunciBahasa);
    sudahPilih = tersimpan != null;
    kode = tersimpan ?? 'id';
  }

  // segarkan = false untuk layar pilih bahasa pertama: halaman berikutnya dibuat baru jadi tidak perlu bangun ulang
  static Future<void> ganti(String nilai, {bool segarkan = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.kunciBahasa, nilai);
    sudahPilih = true;
    final berubah = kode != nilai;
    kode = nilai;
    if (segarkan && berubah) versi.value++;
  }
}
