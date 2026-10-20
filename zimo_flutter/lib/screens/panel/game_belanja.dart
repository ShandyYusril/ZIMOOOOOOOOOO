import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/makanan_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/hasil_game.dart';

// 5 ronde belanja: ambil satu makanan sesuai kelompok gizi yang diminta (tiap benar = 2 poin)
class GameBelanja extends StatefulWidget {
  final List<Makanan> daftar;
  final VoidCallback onSelesai;
  const GameBelanja({super.key, required this.daftar, required this.onSelesai});

  @override
  State<GameBelanja> createState() => _GameBelanjaState();
}

class _GameBelanjaState extends State<GameBelanja> {
  static const _ronde = 5;
  static const _kelompok = ['buah', 'sayur', 'karbo', 'protein'];
  final _acak = Random();
  late String _minta;
  late List<Makanan> _pilihan;
  int _i = 0;
  int _benar = 0;
  Makanan? _dipilih;
  bool _habis = false;

  @override
  void initState() {
    super.initState();
    _soal();
  }

  // Satu makanan benar + tiga pengecoh dari kelompok lain, diacak
  void _soal() {
    _minta = _kelompok[_acak.nextInt(_kelompok.length)];
    final benar = widget.daftar.where((m) => m.kategori == _minta).toList()..shuffle(_acak);
    final lain = widget.daftar.where((m) => m.kategori != _minta).toList()..shuffle(_acak);
    _pilihan = [benar.first, ...lain.take(3)]..shuffle(_acak);
    _dipilih = null;
  }

  Future<void> _pilih(Makanan m) async {
    if (_dipilih != null) return;
    setState(() {
      _dipilih = m;
      if (m.kategori == _minta) _benar++;
    });
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      if (_i < _ronde - 1) {
        _i++;
        _soal();
      } else {
        _habis = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_habis) return HasilGame(skor: _benar * 2, onSelesai: widget.onSelesai);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: Column(
        children: [
          Text(
            '${_i + 1} / $_ronde',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text('🛒', style: AppTheme.judul(54)),
          Text(
            Teks.t('ambil_kategori', {'k': Teks.t('kat_$_minta')}),
            textAlign: TextAlign.center,
            style: AppTheme.judul(24, warna: Colors.white),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              children: [
                for (final m in _pilihan)
                  BouncyTap(
                    onTap: () => _pilih(m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: _dipilih == null
                            ? Colors.white
                            : m.kategori == _minta
                            ? Warna.limau
                            : (m == _dipilih ? const Color(0xFFFFB3B3) : Colors.white),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(m.ikon, style: const TextStyle(fontSize: 52)),
                          Text(
                            m.nama,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
