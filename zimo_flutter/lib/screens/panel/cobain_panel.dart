import 'package:flutter/material.dart';
import '../../data/teks_data.dart';
import '../../models/makanan_model.dart';
import '../../services/makan_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';
import 'makan_panel.dart' show jenisMakanSekarang;

const _kategori = ['buah', 'sayur', 'karbo', 'protein', 'minuman', 'camilan'];

// Katalog asupan makanan per kategori: ketuk untuk lihat gizi dan langsung catat
class CobainPanel extends StatefulWidget {
  const CobainPanel({super.key});

  @override
  State<CobainPanel> createState() => _CobainPanelState();
}

class _CobainPanelState extends State<CobainPanel> {
  String _pilih = 'buah';

  @override
  Widget build(BuildContext context) {
    return PanelKerangka(
      warna: Warna.emas,
      warnaLencana: Warna.hijau,
      warnaIkon: Warna.oranye,
      warnaLabel: Colors.white,
      warnaTeksLabel: Warna.biru,
      warnaPanah: Warna.biru,
      ikon: Icons.restaurant_rounded,
      judul: Teks.t('cobain'),
      child: MuatData<List<Makanan>>(
        ambil: MakanService.daftarMakanan,
        warnaLoading: Colors.white,
        builder: (daftar, _) {
          final tampil = daftar.where((m) => m.kategori == _pilih).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Teks.t('asupan_makan'),
                      style: const TextStyle(color: Color(0xFF7A6A1A), fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(color: Warna.hijau, borderRadius: BorderRadius.circular(8)),
                      child: DropdownButton<String>(
                        value: _pilih,
                        isDense: true,
                        underline: const SizedBox(),
                        dropdownColor: Warna.hijau,
                        iconEnabledColor: Colors.white,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                        items: [for (final k in _kategori) DropdownMenuItem(value: k, child: Text(Teks.t('kat_$k')))],
                        onChanged: (v) => setState(() => _pilih = v!),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: tampil.length,
                  itemBuilder: (_, i) => _Kartu(makanan: tampil[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Kartu extends StatelessWidget {
  final Makanan makanan;
  const _Kartu({required this.makanan});

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _Detail(makanan: makanan),
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              padding: const EdgeInsets.all(3),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: makanan.foto.isEmpty
                    ? Center(child: Text(makanan.ikon, style: const TextStyle(fontSize: 38)))
                    : Image.asset(
                        'assets/images/makanan/${makanan.foto}.jpg',
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            makanan.nama,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// Gizi per porsi + tombol catat cepat
class _Detail extends StatefulWidget {
  final Makanan makanan;
  const _Detail({required this.makanan});

  @override
  State<_Detail> createState() => _DetailState();
}

class _DetailState extends State<_Detail> {
  final _gram = TextEditingController(text: '100');
  bool _loading = false;

  @override
  void dispose() {
    _gram.dispose();
    super.dispose();
  }

  int get _g => int.tryParse(_gram.text) ?? 0;

  Future<void> _catat() async {
    if (_g < 1) return;
    setState(() => _loading = true);
    final (hasil, error) = await MakanService.simpan(jenisMakanSekarang(), widget.makanan.nama, [
      (nama: widget.makanan.nama, gram: _g),
    ]);
    if (!mounted) return;
    Navigator.pop(context);
    final teks =
        error ?? '${Teks.t('tercatat', {'n': '${hasil!.kalori}'})}${hasil.koin > 0 ? '  🪙 +${hasil.koin}' : ''}';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.makanan;
    final f = _g / 100;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${m.ikon}  ${m.nama}', style: AppTheme.judul(28, warna: Warna.biru)),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(Teks.t('berat_porsi'), style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: _gram,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(suffixText: 'gr', isDense: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _nilai(Teks.t('kkal'), (m.kalori * f).round(), Warna.biru),
                _nilai(Teks.t('karbo'), (m.karbo * f).round(), Warna.emas),
                _nilai(Teks.t('lemak'), (m.lemak * f).round(), Warna.hijau),
                _nilai(Teks.t('protein'), (m.protein * f).round(), Warna.pink),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _loading ? null : _catat,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                    )
                  : Text(Teks.t('catat_makan')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nilai(String label, int nilai, Color warna) => Column(
    children: [
      Text('$nilai', style: AppTheme.judul(26, warna: warna)),
      Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Warna.abuTua),
      ),
    ],
  );
}
