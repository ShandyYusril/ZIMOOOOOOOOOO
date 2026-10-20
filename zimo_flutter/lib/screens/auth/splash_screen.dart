import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../services/auth_service.dart';
import '../../services/bahasa_service.dart';
import '../../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    await Future.wait([AuthService.pulihkanSesi(), Future.delayed(const Duration(milliseconds: 1800))]);
    if (!mounted) return;
    if (!BahasaService.sudahPilih) return context.go('/bahasa');
    if (!AuthService.sudahLogin) return context.go('/login');
    // user null = server mati saat buka aplikasi, anggap sudah survei supaya tidak terjebak di survei
    context.go(AuthService.user?.sudahSurvei == false ? '/salam' : '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Warna.hijau,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Zimo', style: AppTheme.judul(96, warna: Colors.white)).animate().scale(duration: 700.ms, curve: Curves.elasticOut),
            Text(Teks.t('tagline'), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600))
                .animate()
                .fadeIn(delay: 500.ms),
          ],
        ),
      ),
    );
  }
}
