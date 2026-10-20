import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/makanan_model.dart';
import '../../services/makan_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/hasil_game.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';
import 'game_belanja.dart';
import 'game_kartu.dart';
import 'game_tangkap.dart';

class GamesPanel extends StatefulWidget {
  const GamesPanel({super.key});

  @override
  State<GamesPanel> createState() => _GamesPanelState();
}

class _GamesPanelState extends State<GamesPanel> {
  int? _main;

  @override
  Widget build(BuildContext context) {
    return PanelKerangka(
      warna: Warna.biru,
      warnaLencana: Warna.hijau,
      warnaIkon: Warna.kuning,
      warnaLabel: Warna.kuning,
      warnaTeksLabel: Warna.hijauTua,
      ikon: Icons.sports_esports_rounded,
      judul: Teks.t('games'),
      child: _main == null
          ? GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              padding: const EdgeInsets.fromLTRB(36, 10, 36, 30),
              children: [
                _Tile(emoji: '🍎🥕', label: Teks.t('game_sehat'), onTap: () => setState(() => _main = 0)),
                _Tile(emoji: '☁️📦', label: Teks.t('game_tangkap'), onTap: () => setState(() => _main = 1)),
                _Tile(emoji: '🛒', label: Teks.t('game_belanja'), onTap: () => setState(() => _main = 2)),
                _Tile(emoji: '🃏', label: Teks.t('game_kartu'), onTap: () => setState(() => _main = 3)),
              ],
            )
          : MuatData<List<Makanan>>(
              ambil: MakanService.daftarMakanan,
              warnaLoading: Colors.white,
              builder: (daftar, _) {
                final pool = daftar.where((m) => m.untukGame).toList();
                void selesai() => setState(() => _main = null);
                return switch (_main) {
                  0 => _SehatAtauTidak(daftar: pool, onSelesai: selesai),
                  1 => GameTangkap(daftar: pool, onSelesai: selesai),
                  2 => GameBelanja(daftar: pool, onSelesai: selesai),
                  _ => GameKartu(daftar: pool, onSelesai: selesai),
                };
              },
            ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;
  const _Tile({required this.emoji, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(34)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// 10 ronde: tebak makanan sehat atau kurang sehat
class _SehatAtauTidak extends StatefulWidget {
  final List<Makanan> daftar;
  final VoidCallback onSelesai;
  const _SehatAtauTidak({required this.daftar, required this.onSelesai});

  @override
  State<_SehatAtauTidak> createState() => _SehatAtauTidakState();
}

class _SehatAtauTidakState extends State<_SehatAtauTidak> {
  static const _ronde = 10;
  late final List<Makanan> _soal = ([...widget.daftar]..shuffle(Random())).take(_ronde).toList();
  int _i = 0;
  int _skor = 0;
  bool? _benar;
  bool _habis = false;

  Future<void> _jawab(bool sehat) async {
    if (_benar != null) return;
    final benar = _soal[_i].sehat == sehat;
    setState(() {
      _benar = benar;
      if (benar) _skor++;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    if (_i < _ronde - 1) {
      setState(() {
        _i++;
        _benar = null;
      });
    } else {
      setState(() => _habis = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_habis) return HasilGame(skor: _skor, onSelesai: widget.onSelesai);
    final m = _soal[_i];
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: Column(
        children: [
          Text(
            '${_i + 1} / $_ronde',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            Teks.t('tanya_game'),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 190,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _benar == null ? Colors.white : (_benar! ? Warna.limau : const Color(0xFFFFB3B3)),
                  borderRadius: BorderRadius.circular(34),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(m.ikon, style: const TextStyle(fontSize: 76)),
                    Text(
                      m.nama,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: _tombol(Teks.t('sehat'), Warna.hijau, () => _jawab(true))),
              const SizedBox(width: 14),
              Expanded(child: _tombol(Teks.t('kurang_sehat'), const Color(0xFFFF6B6B), () => _jawab(false))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tombol(String teks, Color warna, VoidCallback onTap) => BouncyTap(
    onTap: onTap,
    child: Container(
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(27)),
      child: Text(
        teks,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
  );
}
