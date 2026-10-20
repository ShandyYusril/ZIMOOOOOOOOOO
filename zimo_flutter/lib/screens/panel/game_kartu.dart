import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/makanan_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/hasil_game.dart';

// Kartu ingatan: cocokkan 6 pasang makanan. Makin sedikit langkah, makin tinggi nilai
class GameKartu extends StatefulWidget {
  final List<Makanan> daftar;
  final VoidCallback onSelesai;
  const GameKartu({super.key, required this.daftar, required this.onSelesai});

  @override
  State<GameKartu> createState() => _GameKartuState();
}

class _GameKartuState extends State<GameKartu> {
  late final List<Makanan> _kartu = (() {
    final pilih = ([...widget.daftar]..shuffle(Random())).take(6).toList();
    return [...pilih, ...pilih]..shuffle(Random());
  })();
  final _terbuka = <int>{};
  final _cocok = <int>{};
  int _langkah = 0;
  bool _kunci = false;
  bool _habis = false;

  Future<void> _buka(int i) async {
    if (_kunci || _terbuka.contains(i) || _cocok.contains(i)) return;
    setState(() => _terbuka.add(i));
    if (_terbuka.length < 2) return;

    _langkah++;
    final [a, b] = _terbuka.toList();
    _kunci = true;
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      if (_kartu[a] == _kartu[b]) _cocok.addAll([a, b]);
      _terbuka.clear();
      _kunci = false;
      _habis = _cocok.length == _kartu.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 6 langkah (sempurna) = 10, tiap langkah tambahan -1, minimal 1
    if (_habis) return HasilGame(skor: (16 - _langkah).clamp(1, 10), onSelesai: widget.onSelesai);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          Text(
            '${Teks.t('langkah')}: $_langkah',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (var i = 0; i < _kartu.length; i++)
                  BouncyTap(
                    onTap: () => _buka(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _cocok.contains(i) ? Warna.limau : (_terbuka.contains(i) ? Colors.white : Warna.hijau),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: _terbuka.contains(i) || _cocok.contains(i)
                          ? Text(_kartu[i].ikon, style: const TextStyle(fontSize: 40))
                          : Text('?', style: AppTheme.judul(40, warna: Colors.white)),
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
