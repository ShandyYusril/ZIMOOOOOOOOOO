import '../models/aktivitas_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

// Olahraga, informasi, quest harian, dan game
class AktivitasService {
  static Future<List<Olahraga>> daftarOlahraga() async {
    final hasil = await ApiService.ambil('olahraga/list.php');
    return (hasil['data'] as List).map((j) => Olahraga.fromJson(j)).toList();
  }

  // error null = sukses; kalori = kalori terbakar
  static Future<({int kalori, int koin, String? error})> catatOlahraga(int olahragaId, int menit) async {
    final hasil = await ApiService.post('olahraga/simpan.php', {'olahraga_id': olahragaId, 'menit': menit});
    if (hasil['success'] != true) return (kalori: 0, koin: 0, error: hasil['message'] as String?);
    AuthService.perbarui(hasil);
    return (kalori: hasil['kalori'] as int, koin: hasil['koin_didapat'] as int, error: null);
  }

  static Future<List<Informasi>> daftarInformasi() async {
    final hasil = await ApiService.ambil('informasi/list.php');
    return (hasil['data'] as List).map((j) => Informasi.fromJson(j)).toList();
  }

  static Future<List<Quest>> daftarQuest() async {
    final hasil = await ApiService.ambil('quest/list.php');
    return (hasil['data'] as List).map((j) => Quest.fromJson(j)).toList();
  }

  static Future<void> catatQuest(String kode) => ApiService.post('quest/catat.php', {'kode': kode});

  // Return koin yang didapat, atau null kalau gagal
  static Future<int?> klaimQuest(int questId) async {
    final hasil = await ApiService.post('quest/klaim.php', {'quest_id': questId});
    if (hasil['success'] != true) return null;
    AuthService.perbarui(hasil);
    return hasil['koin_didapat'];
  }

  // Return koin yang didapat dari permainan
  static Future<int> selesaiGame(int skor) async {
    final hasil = await ApiService.post('game/selesai.php', {'skor': skor});
    if (hasil['success'] != true) return 0;
    AuthService.perbarui(hasil);
    return hasil['koin_didapat'];
  }
}
