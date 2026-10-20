import '../models/beranda_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class BerandaService {
  static Future<BerandaModel> ambil() async {
    final model = BerandaModel.fromJson(await ApiService.ambil('beranda/data.php'));
    AuthService.user = model.user;
    return model;
  }
}
