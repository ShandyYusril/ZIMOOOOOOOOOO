import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../data/teks_data.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'bouncy_tap.dart';

// Kerangka halaman login/register: judul, Zimo melambai, isian, tombol Google, tautan bawah
class AuthKerangka extends StatefulWidget {
  final String judul;
  final List<Widget> isi;
  final String tanyaAkun;
  final String tautan;
  final VoidCallback onTautan;
  const AuthKerangka({
    super.key,
    required this.judul,
    required this.isi,
    required this.tanyaAkun,
    required this.tautan,
    required this.onTautan,
  });

  @override
  State<AuthKerangka> createState() => _AuthKerangkaState();
}

class _AuthKerangkaState extends State<AuthKerangka> {
  bool _loadingGoogle = false;

  Future<void> _loginGoogle() async {
    if (_loadingGoogle) return;
    setState(() => _loadingGoogle = true);
    final error = await AuthService.loginGoogle();
    if (!mounted) return;
    setState(() => _loadingGoogle = false);
    if (error == null) return context.go(AuthService.user!.sudahSurvei ? '/home' : '/salam');
    if (error.isNotEmpty) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                children: [
                  Text(widget.judul, textAlign: TextAlign.center, style: AppTheme.judul(34)),
                  const SizedBox(height: 8),
                  Image.asset('assets/images/zimo_lambai.png', height: 170)
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(begin: 0, end: -8, duration: 1.2.seconds, curve: Curves.easeInOut),
                  const SizedBox(height: 12),
                  ...widget.isi,
                  const SizedBox(height: 14),
                  _tombolGoogle(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(widget.tanyaAkun, style: const TextStyle(color: Warna.abuTua, fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(width: 4),
                      BouncyTap(
                        onTap: widget.onTautan,
                        child: Text(widget.tautan, style: const TextStyle(color: Warna.hijau, fontWeight: FontWeight.w700, fontSize: 13)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tombolGoogle() => BouncyTap(
    onTap: _loginGoogle,
    child: Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0DDD0), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _loadingGoogle
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3))
              : const Text('G', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
          const SizedBox(width: 10),
          Text(Teks.t('login_google'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    ),
  );
}
