import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/aktivitas_model.dart';
import '../../services/aktivitas_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';

// Nama ikon di tabel olahraga -> IconData
const _ikonOlahraga = {
  'directions_walk': Icons.directions_walk_rounded,
  'directions_run': Icons.directions_run_rounded,
  'directions_bike': Icons.directions_bike_rounded,
  'pool': Icons.pool_rounded,
  'sports_tennis': Icons.sports_tennis_rounded,
  'sports_gymnastics': Icons.sports_gymnastics_rounded,
  'fitness_center': Icons.fitness_center_rounded,
  'self_improvement': Icons.self_improvement_rounded,
  'sports_martial_arts': Icons.sports_martial_arts_rounded,
};

class OlahragaPanel extends StatelessWidget {
  const OlahragaPanel({super.key});

  Future<void> _catat(BuildContext context, Olahraga o) async {
    final lama = await showDialog<int>(
      context: context,
      builder: (_) => _DialogDurasi(nama: o.nama),
    );
    if (lama == null || !context.mounted) return;
    final hasil = await AktivitasService.catatOlahraga(o.id, lama);
    if (!context.mounted) return;
    // Dialog, bukan snackbar: snackbar tertutup panel yang sedang terbuka
    final teks = hasil.error ?? Teks.t('olahraga_hasil', {'k': '${hasil.kalori}', 'n': '${hasil.koin}'});
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        icon: Text(hasil.error == null ? '🔥' : '⚠️', style: const TextStyle(fontSize: 36)),
        content: Text(
          teks,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PanelKerangka(
      warna: Warna.hijau,
      warnaLencana: Warna.kuning,
      warnaIkon: Warna.biru,
      warnaLabel: Warna.biru,
      warnaTeksLabel: Colors.white,
      ikon: Icons.fitness_center_rounded,
      judul: Teks.t('olahraga'),
      child: MuatData<List<Olahraga>>(
        ambil: AktivitasService.daftarOlahraga,
        warnaLoading: Colors.white,
        builder: (daftar, _) => GridView.builder(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 14,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: daftar.length,
          itemBuilder: (_, i) => BouncyTap(
            onTap: () => _catat(context, daftar[i]),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF76942E),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Icon(_ikonOlahraga[daftar[i].ikon] ?? Icons.sports_rounded, color: Colors.white, size: 46),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  daftar[i].nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Dialog isi durasi. Controller dibuang oleh State-nya sendiri supaya aman saat dialog beranimasi keluar
class _DialogDurasi extends StatefulWidget {
  final String nama;
  const _DialogDurasi({required this.nama});

  @override
  State<_DialogDurasi> createState() => _DialogDurasiState();
}

class _DialogDurasiState extends State<_DialogDurasi> {
  final _menit = TextEditingController(text: '30');

  @override
  void dispose() {
    _menit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.nama),
      content: TextField(
        controller: _menit,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: InputDecoration(labelText: Teks.t('durasi'), suffixText: Teks.t('menit')),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(Teks.t('batal'))),
        TextButton(
          onPressed: () => Navigator.pop(context, int.tryParse(_menit.text) ?? 0),
          child: Text(Teks.t('catat')),
        ),
      ],
    );
  }
}
