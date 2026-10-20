import 'package:google_sign_in/google_sign_in.dart';
import '../config/app_config.dart';
import '../data/teks_data.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  static UserModel? user;

  static bool get sudahLogin => ApiService.token != null;

  // Return null kalau sukses, selain itu pesan error
  static Future<String?> login(String email, String password) =>
      _masuk('auth/login.php', {'email': email, 'password': password});

  static Future<String?> register(String nama, String email, String password) =>
      _masuk('auth/register.php', {'nama': nama, 'email': email, 'password': password});

  // Login Google: ambil id_token dari akun Google, backend yang memverifikasi
  static Future<String?> loginGoogle() async {
    try {
      final google = GoogleSignIn.instance;
      await google.initialize(serverClientId: AppConfig.googleClientId);
      final akun = await google.authenticate();
      final idToken = akun.authentication.idToken;
      if (idToken == null) return Teks.t('google_gagal');
      return _masuk('auth/google.php', {'id_token': idToken});
    } on GoogleSignInException catch (e) {
      // Dibatalkan pengguna = tidak perlu pesan
      return e.code == GoogleSignInExceptionCode.canceled ? '' : Teks.t('google_gagal');
    }
  }

  static Future<String?> _masuk(String path, Map<String, dynamic> body) async {
    final hasil = await ApiService.post(path, body);
    if (hasil['success'] != true) return hasil['message'];
    await ApiService.simpanToken(hasil['token']);
    user = UserModel.fromJson(hasil['user']);
    return null;
  }

  // Cek token tersimpan: token ditolak server (401) = hapus, server mati = tetap dianggap login
  static Future<void> pulihkanSesi() async {
    await ApiService.muatToken();
    if (!sudahLogin) return;
    final hasil = await ApiService.get('auth/me.php');
    if (hasil['success'] == true) {
      user = UserModel.fromJson(hasil['user']);
    } else if (hasil['status'] == 401) {
      await ApiService.simpanToken(null);
    }
  }

  // Return null kalau sukses, selain itu pesan error. Field yang tidak diisi tidak diubah.
  // Password diganti hanya kalau passwordBaru diisi (passwordLama wajib untuk akun yang sudah punya password)
  static Future<String?> ubahProfil({
    String? nama,
    String? email,
    String? namaKarakter,
    String passwordLama = '',
    String passwordBaru = '',
  }) async {
    final hasil = await ApiService.post('auth/profil.php', {
      'nama': ?nama,
      'email': ?email,
      'nama_karakter': ?namaKarakter,
      'password_lama': passwordLama,
      'password_baru': passwordBaru,
    });
    if (hasil['success'] != true) return hasil['message'];
    user = UserModel.fromJson(hasil['user']);
    return null;
  }

  // Perbarui data user (mis. koin) dari respon API yang mengembalikan 'user'
  static void perbarui(Map<String, dynamic> hasil) {
    if (hasil['user'] != null) user = UserModel.fromJson(hasil['user']);
  }

  static Future<void> logout() async {
    user = null;
    await ApiService.simpanToken(null);
  }
}
