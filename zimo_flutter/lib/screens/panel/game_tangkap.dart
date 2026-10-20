import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/makanan_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/hasil_game.dart';

// Makanan jatuh dari atas selama 30 detik: ketuk yang sehat (+1), hindari yang kurang sehat (-1)
class GameTangkap extends StatefulWidget {
  final List<Makanan> daftar;
  final VoidCallback onSelesai;
  const GameTangkap({super.key, required this.daftar, required this.onSelesai});

  @override
  State<GameTangkap> createState() => _GameTangkapState();
}

class _Jatuh {
  final Makanan makanan;
  final double x;
  double y = -50;
  final double kecepatan;
  _Jatuh(this.makanan, this.x, this.kecepatan);
}

class _GameTangkapState extends State<GameTangkap> {
  static const _durasi = 30;
  static const _jeda = Duration(milliseconds: 40);
  final _acak = Random();
  final _item = <_Jatuh>[];
  Timer? _timer;
  int _tick = 0;
  int _poin = 0;
  bool _habis = false;
  double _tinggi = 400;
  double _lebar = 300;

  int get _sisa => max(0, _durasi - _tick * _jeda.inMilliseconds ~/ 1000);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_jeda, (_) => _jalan());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _jalan() {
    if (!mounted) return;
    setState(() {
      _tick++;
      // Satu makanan baru tiap ~0.7 detik, separuhnya sengaja yang sehat supaya adil
      if (_tick % 18 == 0) {
        final sehat = _acak.nextBool();
        final cocok = widget.daftar.where((m) => m.sehat == sehat).toList();
        _item.add(
          _Jatuh(
            cocok[_acak.nextInt(cocok.length)],
            _acak.nextDouble() * (_lebar - 64),
            150 + _acak.nextDouble() * 120,
          ),
        );
      }
      for (final i in _item) {
        i.y += i.kecepatan * _jeda.inMilliseconds / 1000;
      }
      _item.removeWhere((i) => i.y > _tinggi);
      if (_sisa == 0) {
        _timer?.cancel();
        _habis = true;
      }
    });
  }

  void _ketuk(_Jatuh i) => setState(() {
    _item.remove(i);
    _poin += i.makanan.sehat ? 1 : -1;
  });

  @override
  Widget build(BuildContext context) {
    // 20 tangkapan sehat bersih = nilai penuh
    if (_habis) return HasilGame(skor: (_poin / 2).round().clamp(0, 10), onSelesai: widget.onSelesai);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${Teks.t('waktu')}: $_sisa',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
              Text(
                '${Teks.t('poin')}: $_poin',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            Teks.t('tanya_tangkap'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (_, c) {
                _tinggi = c.maxHeight;
                _lebar = c.maxWidth;
                return ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    color: Colors.white.withValues(alpha: 0.25),
                    child: Stack(
                      children: [
                        for (final i in _item)
                          Positioned(
                            left: i.x,
                            top: i.y,
                            child: GestureDetector(
                              onTapDown: (_) => _ketuk(i),
                              child: Container(
                                width: 64,
                                height: 64,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                child: Text(i.makanan.ikon, style: AppTheme.judul(36)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
