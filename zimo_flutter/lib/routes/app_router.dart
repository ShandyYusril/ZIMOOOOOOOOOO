import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/survei_model.dart';
import '../screens/auth/bahasa_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/survei/anemia_screen.dart';
import '../screens/survei/hasil_gizi_screen.dart';
import '../screens/survei/salam_screen.dart';
import '../screens/survei/survei_screen.dart';
import '../screens/survei/telur_screen.dart';
import '../services/auth_service.dart';

const _halamanPublik = ['/splash', '/bahasa', '/login', '/register'];

// Data survei yang dikirim antar halaman survei lewat extra
typedef HasilSurvei = ({SurveiModel baru, SurveiModel? lama});

// Transisi geser + pudar untuk semua halaman
CustomTransitionPage _halaman(Widget child, GoRouterState state) => CustomTransitionPage(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 380),
  transitionsBuilder: (_, animasi, _, child) {
    final kurva = CurvedAnimation(parent: animasi, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: kurva,
      child: SlideTransition(
        position: Tween(begin: const Offset(0.12, 0), end: Offset.zero).animate(kurva),
        child: child,
      ),
    );
  },
);

GoRoute _rute(String path, Widget Function(GoRouterState) builder) =>
    GoRoute(path: path, pageBuilder: (_, state) => _halaman(builder(state), state));

// Dibuat lewat fungsi supaya bisa dibuat ulang di halaman yang sama saat bahasa diganti
GoRouter buatRouter([String awal = '/splash']) => GoRouter(
  initialLocation: awal,
  redirect: (_, state) {
    final lokasi = state.matchedLocation;
    if (_halamanPublik.contains(lokasi)) return null;
    if (!AuthService.sudahLogin) return '/login';
    // Belum pernah survei: wajib lewat survei dulu sebelum beranda
    if (lokasi == '/home' && AuthService.user?.sudahSurvei == false) return '/salam';
    return null;
  },
  routes: [
    _rute('/splash', (_) => const SplashScreen()),
    _rute('/bahasa', (_) => const BahasaScreen()),
    _rute('/login', (_) => const LoginScreen()),
    _rute('/register', (_) => const RegisterScreen()),
    _rute('/salam', (_) => const SalamScreen()),
    _rute('/survei', (s) => SurveiScreen(sebelumnya: s.extra as SurveiModel?)),
    _rute('/survei/anemia', (s) {
      final h = s.extra as HasilSurvei;
      return AnemiaScreen(baru: h.baru, lama: h.lama);
    }),
    _rute('/survei/hasil', (s) {
      final h = s.extra as HasilSurvei;
      return HasilGiziScreen(baru: h.baru, lama: h.lama);
    }),
    _rute('/telur', (_) => const TelurScreen()),
    _rute('/home', (_) => const HomeScreen()),
  ],
);
