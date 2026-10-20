import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/aktivitas_model.dart';
import '../../services/aktivitas_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';

// Quest harian: sayur/olahraga/makan terhitung otomatis, tidur/air/minuman manis dicatat manual
class QuestPanel extends StatelessWidget {
  const QuestPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return PanelKerangka(
      warna: Warna.biru,
      warnaLencana: Warna.kuning,
      warnaIkon: Warna.hijauTua,
      warnaLabel: Warna.kuning,
      warnaTeksLabel: Warna.hijauTua,
      warnaPanah: Warna.kuning,
      ikon: Icons.assignment_rounded,
      judul: Teks.t('quest_harian'),
      child: MuatData<List<Quest>>(
        ambil: AktivitasService.daftarQuest,
        warnaLoading: Colors.white,
        builder: (daftar, muatUlang) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
          itemCount: daftar.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _KartuQuest(quest: daftar[i], onUbah: muatUlang),
        ),
      ),
    );
  }
}

class _KartuQuest extends StatelessWidget {
  final Quest quest;
  final Future<void> Function() onUbah;
  const _KartuQuest({required this.quest, required this.onUbah});

  Future<void> _klaim(BuildContext context) async {
    final koin = await AktivitasService.klaimQuest(quest.id);
    if (!context.mounted) return;
    if (koin != null)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('🪙 ${Teks.t('dapat_koin', {'n': '$koin'})}')));
    await onUbah();
  }

  @override
  Widget build(BuildContext context) {
    final bisaKlaim = quest.selesai && !quest.diklaim;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(quest.judul, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ),
              if (quest.manual && !quest.selesai)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    await AktivitasService.catatQuest(quest.kode);
                    await onUbah();
                  },
                  icon: const Icon(Icons.add_circle_rounded, color: Warna.biru, size: 28),
                ),
              BouncyTap(
                onTap: bisaKlaim ? () => _klaim(context) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: bisaKlaim ? Warna.hijau : Warna.abu,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    quest.diklaim ? Teks.t('diklaim') : '${Teks.t('klaim')} 🪙${quest.hadiah}',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: quest.progres / quest.target,
                  minHeight: 18,
                  backgroundColor: const Color(0xFFEEEEEE),
                  color: Warna.kuning,
                ),
              ),
              Text(
                '${quest.progres} / ${quest.target}',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Warna.abuTua),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
