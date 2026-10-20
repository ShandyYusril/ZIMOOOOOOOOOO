import 'package:flutter/material.dart';
import '../data/teks_data.dart';
import '../services/aktivitas_service.dart';
import '../theme/app_theme.dart';

// Layar akhir semua game: kirim skor (0-10) ke server, tampilkan koin yang didapat
class HasilGame extends StatefulWidget {
  final int skor;
  final VoidCallback onSelesai;
  const HasilGame({super.key, required this.skor, required this.onSelesai});

  @override
  State<HasilGame> createState() => _HasilGameState();
}

class _HasilGameState extends State<HasilGame> {
  late final Future<int> _koin = AktivitasService.selesaiGame(widget.skor);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(widget.skor >= 6 ? 'assets/images/zimo_semangat.png' : 'assets/images/zimo_sedih.png', height: 180),
          const SizedBox(height: 10),
          Text('${widget.skor} / 10', style: AppTheme.judul(46, warna: Colors.white)),
          FutureBuilder<int>(
            future: _koin,
            builder: (_, snap) => Text(
              snap.hasData ? '🪙 ${Teks.t('dapat_koin', {'n': '${snap.data}'})}' : '...',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: widget.onSelesai, child: Text(Teks.t('selesai'))),
        ],
      ),
    );
  }
}
