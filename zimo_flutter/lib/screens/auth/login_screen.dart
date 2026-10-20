import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_kerangka.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _sembunyi = true;

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) return _pesan(Teks.t('isi_semua'));
    setState(() => _loading = true);
    final error = await AuthService.login(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    error == null ? context.go(AuthService.user!.sudahSurvei ? '/home' : '/salam') : _pesan(error);
  }

  void _pesan(String teks) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthKerangka(
      judul: Teks.t('login_judul'),
      tanyaAkun: Teks.t('belum_punya_akun'),
      tautan: Teks.t('daftar'),
      onTautan: () => context.go('/register'),
      isi: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: _hias(Teks.t('email'), Icons.alternate_email_rounded),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: _sembunyi,
          onSubmitted: (_) => _login(),
          decoration: _hias(Teks.t('password'), Icons.lock_rounded).copyWith(
            suffixIcon: IconButton(
              icon: Icon(_sembunyi ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: Warna.abuTua),
              onPressed: () => setState(() => _sembunyi = !_sembunyi),
            ),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _loading ? null : _login,
          child: _loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
              : Text(Teks.t('masuk')),
        ),
      ],
    );
  }
}

// Gaya kolom isian auth (dipakai juga register)
InputDecoration _hias(String hint, IconData ikon) => InputDecoration(
  hintText: hint,
  prefixIcon: Icon(ikon, color: Warna.hijau),
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: Color(0xFFE0DDD0))),
  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: Color(0xFFE0DDD0))),
  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: Warna.hijau, width: 2)),
);

InputDecoration hiasAuth(String hint, IconData ikon) => _hias(hint, ikon);
