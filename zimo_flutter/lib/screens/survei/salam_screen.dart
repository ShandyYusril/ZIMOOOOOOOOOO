import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/tombol_lanjut.dart';

// Sapaan pertama Zimo sebelum survei
class SalamScreen extends StatelessWidget {
  const SalamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: Warna.krem,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Warna.hijauTua, width: 2),
                ),
                child: Text(
                  Teks.t('salam'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Warna.hijauTua, fontSize: 19, fontWeight: FontWeight.w700),
                ),
              ).animate().fadeIn().slideY(begin: -0.3),
              Expanded(
                child: Center(
                  child: Image.asset('assets/images/zimo_normal.png', height: 300)
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(begin: 0, end: -10, duration: 1.1.seconds, curve: Curves.easeInOut),
                ),
              ),
              TombolLanjut(onTap: () => context.go('/survei')),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
