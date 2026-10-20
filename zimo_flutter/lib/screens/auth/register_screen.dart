import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../services/auth_service.dart';
import '../../widgets/auth_kerangka.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  Future<void> _daftar() async {
    if (_nama.text.trim().isEmpty || _email.text.trim().isEmpty || _password.text.isEmpty) return _pesan(Teks.t('isi_semua'));
    if (_password.text.length < 3) return _pesan(Teks.t('password_pendek'));
    setState(() => _loading = true);
    final error = await AuthService.register(_nama.text.trim(), _email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    error == null ? context.go('/salam') : _pesan(error);
  }

  void _pesan(String teks) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthKerangka(
      judul: Teks.t('register_judul'),
      tanyaAkun: Teks.t('sudah_punya_akun'),
      tautan: Teks.t('masuk'),
      onTautan: () => context.go('/login'),
      isi: [
        TextField(controller: _nama, textCapitalization: TextCapitalization.words, decoration: hiasAuth(Teks.t('nama'), Icons.person_rounded)),
        const SizedBox(height: 12),
        TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: hiasAuth(Teks.t('email'), Icons.alternate_email_rounded)),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: true,
          onSubmitted: (_) => _daftar(),
          decoration: hiasAuth(Teks.t('password'), Icons.lock_rounded),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _loading ? null : _daftar,
          child: _loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
              : Text(Teks.t('daftar')),
        ),
      ],
    );
  }
}
