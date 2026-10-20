import 'dart:convert';
import 'dart:io';
import '../models/makanan_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

// Hasil pencatatan makan dari server
class HasilMakan {
  final int kalori, koin;
  final double protein, lemak, karbo;
  final List<String> peringatanAlergi;
  final List<({String nama, int gram, int kalori})> items;

  HasilMakan({
    required this.kalori,
    required this.koin,
    required this.protein,
    required this.lemak,
    required this.karbo,
    required this.peringatanAlergi,
    required this.items,
  });
}

class MakanService {
  static List<Makanan>? _cache;

  // Database makanan jarang berubah, cukup diambil sekali
  static Future<List<Makanan>> daftarMakanan() async {
    if (_cache != null) return _cache!;
    final hasil = await ApiService.ambil('makanan/list.php');
    return _cache = (hasil['data'] as List).map((j) => Makanan.fromJson(j)).toList();
  }

  static Future<List<CatatanMakan>> hariIni() async {
    final hasil = await ApiService.ambil('makan/hari_ini.php');
    return (hasil['data'] as List).map((j) => CatatanMakan.fromJson(j)).toList();
  }

  // AI menebak bahan & berat dari foto. Return (daftar, null) atau (null, pesan error)
  static Future<(List<({String nama, int gram})>?, String?)> kenali(File foto) async {
    final hasil = await ApiService.post('makan/kenali.php', {
      'gambar': base64Encode(await foto.readAsBytes()),
    }, batasWaktu: const Duration(seconds: 45));
    if (hasil['success'] != true) return (null, hasil['message'] as String?);
    return ([for (final i in hasil['items'] as List) (nama: i['nama'] as String, gram: i['gram'] as int)], null);
  }

  // Return (hasil, null) kalau sukses, atau (null, pesan error). items: [{nama, gram}]
  static Future<(HasilMakan?, String?)> simpan(String jenis, String menu, List<({String nama, int gram})> items) async {
    final hasil = await ApiService.post('makan/simpan.php', {
      'jenis': jenis,
      'menu': menu,
      'items': items.map((i) => {'nama': i.nama, 'gram': i.gram}).toList(),
    });
    if (hasil['success'] != true) return (null, hasil['message'] as String?);
    AuthService.perbarui(hasil);
    return (
      HasilMakan(
        kalori: hasil['kalori'],
        koin: hasil['koin_didapat'],
        protein: (hasil['protein'] as num).toDouble(),
        lemak: (hasil['lemak'] as num).toDouble(),
        karbo: (hasil['karbo'] as num).toDouble(),
        peringatanAlergi: List<String>.from(hasil['peringatan_alergi']),
        items: (hasil['items'] as List)
            .map((i) => (nama: i['nama'] as String, gram: i['gram'] as int, kalori: i['kalori'] as int))
            .toList(),
      ),
      null,
    );
  }
}
