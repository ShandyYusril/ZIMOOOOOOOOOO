import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/teks_data.dart';
import '../../models/survei_model.dart';
import '../../services/survei_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bar_survei.dart';
import '../../widgets/isian_pill.dart';
import '../../widgets/pilihan_tombol.dart';
import '../../widgets/roda_angka.dart';
import '../../widgets/tombol_lanjut.dart';

// Survei gizi: dipakai saat pertama kali (dengan langkah nama karakter) dan tiap survei ulang (sebelumnya = isi awal)
class SurveiScreen extends StatefulWidget {
  final SurveiModel? sebelumnya;
  const SurveiScreen({super.key, this.sebelumnya});

  @override
  State<SurveiScreen> createState() => _SurveiScreenState();
}

class _SurveiScreenState extends State<SurveiScreen> {
  static const _namaAcak = ['Zimo', 'Mimo', 'Bubu', 'Nana', 'Kiko', 'Momo', 'Pipi', 'Lulu', 'Kuki', 'Bobo'];

  final _jawaban = JawabanSurvei();
  final _nama = TextEditingController();
  final _alergi = TextEditingController();
  late final List<String> _langkah = [if (widget.sebelumnya == null) 'nama', 'usia', 'gender', 'tinggi', 'berat', 'aktivitas', 'alergi', 'kesemutan', 'kulit', 'sayur', 'minuman'];
  int _i = 0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final s = widget.sebelumnya;
    if (s != null) {
      _jawaban
        ..usia = s.usia
        ..gender = s.gender
        ..tinggi = s.tinggi
        ..berat = s.berat.round()
        ..aktivitas = s.aktivitas
        ..alergi = s.alergi
        ..kesemutan = s.kesemutan
        ..kulitKering = s.kulitKering
        ..sayur = s.sayur
        ..minuman = s.minuman;
      _alergi.text = s.alergi;
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _alergi.dispose();
    super.dispose();
  }

  void _pesan(String teks) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  void _kembali() => _i == 0 ? (context.canPop() ? context.pop() : null) : setState(() => _i--);

  Future<void> _lanjut() async {
    if (_langkah[_i] == 'nama') {
      if (_nama.text.trim().isEmpty) return _pesan(Teks.t('nama_karakter_wajib'));
      _jawaban.namaKarakter = _nama.text.trim();
    }
    if (_langkah[_i] == 'alergi') _jawaban.alergi = _alergi.text.trim();
    if (_i < _langkah.length - 1) return setState(() => _i++);

    setState(() => _loading = true);
    final (hasil, error) = await SurveiService.simpan(_jawaban);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) return _pesan(error);
    context.go('/survei/anemia', extra: (baru: hasil!, lama: widget.sebelumnya));
  }

  @override
  Widget build(BuildContext context) {
    final langkah = _langkah[_i];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Langkah nama punya tampilan sendiri tanpa bar progres
            if (langkah == 'nama')
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _kembali,
                  icon: const Icon(Icons.chevron_left_rounded, color: Warna.hijauTua, size: 34),
                ),
              )
            else
              BarSurvei(progres: _i / (_langkah.length - 1), onKembali: _kembali),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(key: ValueKey(langkah), child: _isi(langkah)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (langkah == 'nama')
                    IconButton.outlined(
                      onPressed: () => setState(() => _nama.text = _namaAcak[Random().nextInt(_namaAcak.length)]),
                      icon: const Icon(Icons.casino_rounded, color: Warna.hijau),
                      style: IconButton.styleFrom(side: const BorderSide(color: Warna.hijau), minimumSize: const Size(48, 48)),
                    )
                  else
                    const SizedBox(width: 48),
                  TombolLanjut(onTap: _lanjut, loading: _loading),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _judul(String kunci) => Padding(
    padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
    child: Text(Teks.t(kunci), textAlign: TextAlign.center, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w700, height: 1.3)),
  );

  // Satu daftar pilihan vertikal. nilai: kunci tersimpan, teks: label
  Widget _pilihan(String kunci, List<(String, String, Widget?)> opsi, String terpilih, ValueChanged<String> onPilih) => Column(
    children: [
      _judul(kunci),
      Expanded(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (nilai, teks, depan) in opsi) ...[
                  PilihanTombol(teks: teks, dipilih: terpilih == nilai, depan: depan, onTap: () => setState(() => onPilih(nilai))),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _angka(String kunci, int min, int max, int awal, ValueChanged<int> onChanged) =>
      Column(children: [_judul(kunci), Expanded(child: Center(child: RodaAngka(min: min, max: max, awal: awal, onChanged: onChanged)))]);

  Widget _ya(String kunci, bool nilai, ValueChanged<bool> onPilih) => _pilihan(
    kunci,
    [('ya', Teks.t('ya'), null), ('tidak', Teks.t('tidak'), null)],
    nilai ? 'ya' : 'tidak',
    (v) => onPilih(v == 'ya'),
  );

  List<(String, String, Widget?)> get _frekuensi => [
    ('setiap', Teks.t('setiap_hari'), null),
    ('3x', Teks.t('tiga_x'), null),
    ('seminggu', Teks.t('seminggu_sekali'), null),
    ('sebulan', Teks.t('sebulan_sekali'), null),
  ];

  Widget _bar(Color warna, int terisi) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (var n = 1; n <= 3; n++)
        Container(
          width: 7,
          height: 8.0 + n * 6,
          margin: const EdgeInsets.only(right: 2),
          decoration: BoxDecoration(color: n <= terisi ? warna : Colors.white, borderRadius: BorderRadius.circular(2)),
        ),
    ],
  );

  Widget _wajah(Color rambut) => CircleAvatar(
    radius: 16,
    backgroundColor: const Color(0xFFFFE0CC),
    child: Icon(Icons.person_rounded, color: rambut, size: 22),
  );

  Widget _isi(String langkah) => switch (langkah) {
    'nama' => Column(
      children: [
        _judul('nama_karakter'),
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset('assets/images/zimo_kaget.png', height: 260),
              Positioned(bottom: 90, left: 40, right: 40, child: IsianPill(controller: _nama, hint: Teks.t('tulis_disini'), maksHuruf: 20)),
            ],
          ),
        ),
      ],
    ),
    'usia' => _angka('tanya_usia', 5, 100, _jawaban.usia, (v) => _jawaban.usia = v),
    'gender' => _pilihan(
      'tanya_gender',
      [('L', Teks.t('laki'), _wajah(Colors.black87)), ('P', Teks.t('perempuan'), _wajah(Colors.brown))],
      _jawaban.gender,
      (v) => _jawaban.gender = v,
    ),
    'tinggi' => _angka('tanya_tinggi', 100, 220, _jawaban.tinggi, (v) => _jawaban.tinggi = v),
    'berat' => _angka('tanya_berat', 20, 200, _jawaban.berat, (v) => _jawaban.berat = v),
    'aktivitas' => _pilihan(
      'tanya_aktivitas',
      [
        ('ringan', Teks.t('ringan'), _bar(Warna.merah, 1)),
        ('sedang', Teks.t('sedang'), _bar(Warna.kuning, 2)),
        ('berat', Teks.t('berat'), _bar(Warna.hijau, 3)),
      ],
      _jawaban.aktivitas,
      (v) => _jawaban.aktivitas = v,
    ),
    'alergi' => Column(
      children: [
        _judul('tanya_alergi'),
        Expanded(
          child: Center(
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 32), child: IsianPill(controller: _alergi, hint: Teks.t('tulis_disini'))),
          ),
        ),
      ],
    ),
    'kesemutan' => _ya('tanya_kesemutan', _jawaban.kesemutan, (v) => _jawaban.kesemutan = v),
    'kulit' => _ya('tanya_kulit', _jawaban.kulitKering, (v) => _jawaban.kulitKering = v),
    'sayur' => _pilihan('tanya_sayur', _frekuensi, _jawaban.sayur, (v) => _jawaban.sayur = v),
    _ => _pilihan('tanya_minuman', _frekuensi, _jawaban.minuman, (v) => _jawaban.minuman = v),
  };
}
