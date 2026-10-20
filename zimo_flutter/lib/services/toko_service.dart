import '../models/aktivitas_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class TokoService {
  // jenis: 'latar' atau 'baju'
  static Future<List<ItemToko>> daftar(String jenis) async {
    final hasil = await ApiService.ambil('toko/list.php?jenis=$jenis');
    return (hasil['data'] as List).map((j) => ItemToko.fromJson(j)).toList();
  }

  // Return null kalau sukses, selain itu pesan error
  static Future<String?> beli(int itemId) async {
    final hasil = await ApiService.post('toko/beli.php', {'item_id': itemId});
    if (hasil['success'] != true) return hasil['message'];
    AuthService.perbarui(hasil);
    return null;
  }

  static Future<String?> pakai(int itemId, bool pakai) async {
    final hasil = await ApiService.post('toko/pakai.php', {'item_id': itemId, 'pakai': pakai});
    return hasil['success'] == true ? null : hasil['message'];
  }
}
