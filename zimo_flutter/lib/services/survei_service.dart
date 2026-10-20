import '../models/survei_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

// Jawaban survei yang diisi bertahap di layar survei
class JawabanSurvei {
  String namaKarakter = '';
  int usia = 21;
  String gender = 'L';
  int tinggi = 170;
  int berat = 60;
  String aktivitas = 'sedang';
  String alergi = '';
  bool kesemutan = false;
  bool kulitKering = false;
  String sayur = '3x';
  String minuman = 'seminggu';

  Map<String, dynamic> toJson() => {
    'nama_karakter': namaKarakter,
    'usia': usia,
    'gender': gender,
    'tinggi': tinggi,
    'berat': berat,
    'aktivitas': aktivitas,
    'alergi': alergi,
    'kesemutan': kesemutan,
    'kulit_kering': kulitKering,
    'sayur': sayur,
    'minuman': minuman,
  };
}

class SurveiService {
  // Return (hasil, null) kalau sukses, atau (null, pesan error)
  static Future<(SurveiModel?, String?)> simpan(JawabanSurvei jawaban) async {
    final hasil = await ApiService.post('survei/simpan.php', jawaban.toJson());
    if (hasil['success'] != true) return (null, hasil['message'] as String?);
    AuthService.perbarui(hasil);
    return (SurveiModel.fromJson(hasil['survei']), null);
  }

  // Terbaru dulu
  static Future<List<SurveiModel>> riwayat() async {
    final hasil = await ApiService.ambil('survei/riwayat.php');
    return (hasil['data'] as List).map((j) => SurveiModel.fromJson(j)).toList();
  }
}
