import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../models/beranda_model.dart';
import '../../services/auth_service.dart';
import '../../services/bahasa_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/isian_pill.dart';
import '../../widgets/panel_kerangka.dart';
import '../../widgets/pilihan_tombol.dart';

// Profil (nama, email, nama karakter), ubah password, bahasa, keluar
class PengaturanPanel extends StatefulWidget {
  final BerandaModel data;
  const PengaturanPanel({super.key, required this.data});

  @override
  State<PengaturanPanel> createState() => _PengaturanPanelState();
}

class _PengaturanPanelState extends State<PengaturanPanel> {
  late final _nama = TextEditingController(text: widget.data.user.nama);
  late final _email = TextEditingController(text: widget.data.user.email);
  late final _karakter = TextEditingController(text: widget.data.user.namaKarakter);
  final _passwordLama = TextEditingController();
  final _passwordBaru = TextEditingController();
  final _passwordUlang = TextEditingController();
  bool _loadingProfil = false;
  bool _loadingPassword = false;
  // Pesan tampil di dalam panel (snackbar akan tertutup panel)
  String? _pesanProfil;
  String? _pesanPassword;
  bool _pesanProfilOk = false;
  bool _pesanPasswordOk = false;

  @override
  void dispose() {
    for (final c in [_nama, _email, _karakter, _passwordLama, _passwordBaru, _passwordUlang]) {
      c.dispose();
    }
    super.dispose();
  }

  void _beriTahuProfil(String pesan, bool ok) => setState(() {
    _pesanProfil = pesan;
    _pesanProfilOk = ok;
  });

  void _beriTahuPassword(String pesan, bool ok) => setState(() {
    _pesanPassword = pesan;
    _pesanPasswordOk = ok;
  });

  Future<void> _simpanProfil() async {
    if (_nama.text.trim().isEmpty || _email.text.trim().isEmpty) return _beriTahuProfil(Teks.t('nama_wajib'), false);
    if (_karakter.text.trim().isEmpty) return _beriTahuProfil(Teks.t('nama_karakter_wajib'), false);
    setState(() => _loadingProfil = true);
    final error = await AuthService.ubahProfil(
      nama: _nama.text.trim(),
      email: _email.text.trim(),
      namaKarakter: _karakter.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _loadingProfil = false;
      _pesanProfil = error ?? Teks.t('profil_diperbarui');
      _pesanProfilOk = error == null;
    });
  }

  Future<void> _ubahPassword() async {
    final perluLama = widget.data.user.punyaPassword;
    if (_passwordBaru.text.isEmpty || (perluLama && _passwordLama.text.isEmpty)) {
      return _beriTahuPassword(Teks.t('isi_semua'), false);
    }
    if (_passwordBaru.text.length < 3) return _beriTahuPassword(Teks.t('password_pendek'), false);
    if (_passwordBaru.text != _passwordUlang.text) return _beriTahuPassword(Teks.t('password_tidak_sama'), false);
    setState(() => _loadingPassword = true);
    final error = await AuthService.ubahProfil(passwordLama: _passwordLama.text, passwordBaru: _passwordBaru.text);
    if (!mounted) return;
    setState(() {
      _loadingPassword = false;
      _pesanPassword = error ?? Teks.t('password_diubah');
      _pesanPasswordOk = error == null;
      if (error == null) {
        _passwordLama.clear();
        _passwordBaru.clear();
        _passwordUlang.clear();
      }
    });
  }

  Future<void> _logout() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(Teks.t('keluar')),
        content: Text(Teks.t('keluar_tanya')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(Teks.t('batal'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(Teks.t('keluar'))),
        ],
      ),
    );
    if (yakin != true) return;
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pop(context);
    context.go('/login');
  }

  // Panel ditutup dulu karena ganti bahasa membangun ulang seluruh aplikasi
  Future<void> _bahasa(String kode) async {
    Navigator.pop(context);
    await BahasaService.ganti(kode);
  }

  Widget _judul(String teks) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 8),
    child: Text(teks, style: AppTheme.judul(20, warna: Warna.biru)),
  );

  Widget _label(String teks) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4, left: 6),
    child: Text(teks, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
  );

  Widget _info(String? pesan, bool ok) => pesan == null
      ? const SizedBox(height: 4)
      : Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            pesan,
            textAlign: TextAlign.center,
            style: TextStyle(color: ok ? Warna.hijauTua : Warna.merahTua, fontWeight: FontWeight.w700, fontSize: 12.5),
          ),
        );

  Widget _tombol(String teks, bool loading, VoidCallback onTap) => Align(
    child: ElevatedButton(
      onPressed: loading ? null : onTap,
      child: loading
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
          : Text(teks),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final perluLama = widget.data.user.punyaPassword;
    return PanelKerangka(
      warna: Colors.white,
      warnaLencana: Warna.biru,
      warnaLabel: Warna.biru,
      warnaTeksLabel: Colors.white,
      warnaPanah: Warna.biru,
      ikon: Icons.settings_rounded,
      judul: Teks.t('pengaturan'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
        children: [
          _judul(Teks.t('profil')),
          _label(Teks.t('nama')),
          IsianPill(controller: _nama, hint: Teks.t('nama')),
          _label(Teks.t('email')),
          IsianPill(controller: _email, hint: Teks.t('email'), tipe: TextInputType.emailAddress),
          _label(Teks.t('label_karakter')),
          IsianPill(controller: _karakter, hint: Teks.t('tulis_disini'), maksHuruf: 20),
          _info(_pesanProfil, _pesanProfilOk),
          const SizedBox(height: 6),
          _tombol(Teks.t('simpan'), _loadingProfil, _simpanProfil),
          _judul(Teks.t('ubah_password')),
          if (perluLama) ...[
            _label(Teks.t('password_lama')),
            IsianPill(controller: _passwordLama, hint: Teks.t('password_lama'), rahasia: true),
          ],
          _label(Teks.t('password_baru')),
          IsianPill(controller: _passwordBaru, hint: Teks.t('password_baru'), rahasia: true),
          _label(Teks.t('ulangi_password')),
          IsianPill(controller: _passwordUlang, hint: Teks.t('ulangi_password'), rahasia: true),
          _info(_pesanPassword, _pesanPasswordOk),
          const SizedBox(height: 6),
          _tombol(Teks.t('ubah_password'), _loadingPassword, _ubahPassword),
          _judul(Teks.t('bahasa')),
          PilihanTombol(
            teks: 'Bahasa Indonesia',
            dipilih: BahasaService.indo,
            depan: const Text('🇮🇩', style: TextStyle(fontSize: 20)),
            onTap: () => _bahasa('id'),
          ),
          const SizedBox(height: 10),
          PilihanTombol(
            teks: 'English',
            dipilih: !BahasaService.indo,
            depan: const Text('🇬🇧', style: TextStyle(fontSize: 20)),
            onTap: () => _bahasa('en'),
          ),
          const SizedBox(height: 26),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            label: Text(Teks.t('keluar')),
            style: OutlinedButton.styleFrom(
              foregroundColor: Warna.merahTua,
              side: const BorderSide(color: Warna.merahTua, width: 2),
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
