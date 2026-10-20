// Pengaturan aplikasi. 10.0.2.2 = localhost laptop dilihat dari emulator Android
class AppConfig {
  // static const baseUrl = 'http://10.0.2.2:2000/backend';
  static const baseUrl = 'https://apiaplikasi.jokiweb.com/fluttergamezimo';
  // Web Client ID Google Cloud Console (bukan Android Client ID), sama dengan GOOGLE_CLIENT_ID di backend/auth/google.php
  static const googleClientId = '474607458985-lu1pjm32e0fnm3tgce25voe53gs8t5vb.apps.googleusercontent.com';
  static const kunciToken = 'token';
  static const kunciBahasa = 'bahasa';
  static const batasWaktuRequest = Duration(seconds: 10);
}
