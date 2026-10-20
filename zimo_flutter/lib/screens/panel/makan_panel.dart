import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/teks_data.dart';
import '../../models/beranda_model.dart';
import '../../models/makanan_model.dart';
import '../../services/makan_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bouncy_tap.dart';
import '../../widgets/muat_data.dart';
import '../../widgets/panel_kerangka.dart';

// Satu baris bahan makanan yang sedang diisi
class _Baris {
  final nama = TextEditingController();
  final fokus = FocusNode();
  final gram = TextEditingController();

  _Baris([String namaAwal = '', int? gramAwal]) {
    nama.text = namaAwal;
    if (gramAwal != null) gram.text = '$gramAwal';
  }

  void buang() {
    nama.dispose();
    fokus.dispose();
    gram.dispose();
  }
}

// Jenis makan default berdasarkan jam sekarang
String jenisMakanSekarang() {
  final jam = DateTime.now().hour;
  if (jam >= 5 && jam < 10) return 'sarapan';
  return (jam >= 11 && jam < 15) || (jam >= 18 && jam < 21) ? 'berat' : 'camilan';
}

class MakanPanel extends StatelessWidget {
  final BerandaModel data;
  const MakanPanel({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return PanelKerangka(
      warna: Colors.white,
      warnaLencana: Colors.white,
      warnaIkon: Warna.hijau,
      warnaLabel: Warna.hijau,
      warnaTeksLabel: Colors.white,
      warnaPanah: Warna.hijau,
      warnaTepi: Warna.hijau,
      ikon: Icons.add_rounded,
      judul: Teks.t('makan'),
      child: MuatData<List<Makanan>>(
        ambil: MakanService.daftarMakanan,
        builder: (daftar, _) => _FormMakan(daftar: daftar, energiHariIni: data.asupan.energi.round()),
      ),
    );
  }
}

class _FormMakan extends StatefulWidget {
  final List<Makanan> daftar;
  final int energiHariIni;
  const _FormMakan({required this.daftar, required this.energiHariIni});

  @override
  State<_FormMakan> createState() => _FormMakanState();
}

class _FormMakanState extends State<_FormMakan> {
  final _menu = TextEditingController();
  final _baris = [_Baris(), _Baris()];
  String _jenis = jenisMakanSekarang();
  File? _foto;
  bool _loading = false;
  bool _mengenali = false;
  HasilMakan? _hasil;

  @override
  void dispose() {
    _menu.dispose();
    for (final b in _baris) {
      b.buang();
    }
    super.dispose();
  }

  void _pesan(String teks) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _ambilFoto() async {
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text(Teks.t('galeri')),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: Text(Teks.t('kamera')),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (sumber == null) return;
    try {
      final gambar = await ImagePicker().pickImage(source: sumber, maxWidth: 640, imageQuality: 70);
      if (gambar == null) return;
      setState(() => _foto = File(gambar.path));
      _kenali();
    } catch (_) {
      _pesan(Teks.t('foto_gagal'));
    }
  }

  // AI menebak bahan & berat dari foto, hasilnya mengisi baris (masih bisa diubah/hapus/tambah manual)
  Future<void> _kenali() async {
    setState(() => _mengenali = true);
    final (items, error) = await MakanService.kenali(_foto!);
    if (!mounted) return;
    setState(() => _mengenali = false);
    if (error != null) return _pesan(error);
    if (items!.isEmpty) return _pesan(Teks.t('kenali_kosong'));
    // Dibuang setelah frame supaya TextField lama sudah lepas dari tree
    final lama = [..._baris];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final b in lama) {
        b.buang();
      }
    });
    setState(() {
      _baris
        ..clear()
        ..addAll([for (final i in items) _Baris(i.nama, i.gram)]);
    });
  }

  Future<void> _simpan() async {
    final items = [
      for (final b in _baris)
        if (b.nama.text.trim().isNotEmpty && (int.tryParse(b.gram.text) ?? 0) > 0)
          (nama: b.nama.text.trim(), gram: int.parse(b.gram.text)),
    ];
    if (items.isEmpty) return _pesan(Teks.t('isi_makanan'));
    setState(() => _loading = true);
    final (hasil, error) = await MakanService.simpan(_jenis, _menu.text.trim(), items);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _hasil = hasil;
    });
    if (error != null) return _pesan(error);
    if (hasil!.peringatanAlergi.isNotEmpty) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          icon: const Text('⚠️', style: TextStyle(fontSize: 36)),
          title: Text(Teks.t('peringatan_alergi')),
          content: Text(Teks.t('alergi_isi', {'a': hasil.peringatanAlergi.join(', ')})),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _hasil == null ? _input() : _ringkasan(_hasil!);

  Widget _input() {
    final sekarang = TimeOfDay.now();
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${Teks.t('hari_ini')}, ${sekarang.hour.toString().padLeft(2, '0')}.${sekarang.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: Warna.abuTua, fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                  PopupMenuButton<String>(
                    initialValue: _jenis,
                    onSelected: (v) => setState(() => _jenis = v),
                    itemBuilder: (_) => [
                      for (final j in ['sarapan', 'berat', 'camilan'])
                        PopupMenuItem(value: j, child: Text(Teks.t('jenis_$j'))),
                    ],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          Teks.t('jenis_$_jenis'),
                          style: const TextStyle(color: Warna.abuTua, fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                        const Icon(Icons.arrow_drop_down_rounded, color: Warna.abuTua),
                      ],
                    ),
                  ),
                ],
              ),
              Text(
                Teks.t('total_hari_ini', {'n': '${widget.energiHariIni}'}),
                style: const TextStyle(color: Warna.hijau, fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              if (_foto != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: Image.file(_foto!, height: 170, width: double.infinity, fit: BoxFit.cover),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    Teks.t(_mengenali ? 'kenali_loading' : 'foto_catatan'),
                    style: const TextStyle(fontSize: 10.5, color: Warna.abuTua, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              TextField(
                controller: _menu,
                style: const TextStyle(color: Warna.biru, fontWeight: FontWeight.w800, fontSize: 18),
                decoration: InputDecoration(
                  hintText: Teks.t('nama_menu'),
                  hintStyle: TextStyle(
                    color: Warna.biru.withValues(alpha: 0.45),
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < _baris.length; i++) _barisItem(i),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _baris.add(_Baris())),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                  label: Text(Teks.t('menu_tambahan')),
                  style: TextButton.styleFrom(foregroundColor: Warna.abuTua),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
          child: Row(
            children: [
              _mini(Icons.image_rounded, Teks.t('galeri'), _ambilFoto),
              Expanded(
                child: Center(
                  child: ElevatedButton(
                    onPressed: _loading || _mengenali ? null : _simpan,
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                          )
                        : Text('${Teks.t(_foto != null ? 'analisis' : 'lanjut')}  ›'),
                  ),
                ),
              ),
              _mini(Icons.keyboard_rounded, Teks.t('ketik'), () => setState(() => _foto = null)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _barisItem(int i) {
    final b = _baris[i];
    return Padding(
      key: ObjectKey(b),
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Autocomplete<Makanan>(
              textEditingController: b.nama,
              focusNode: b.fokus,
              displayStringForOption: (m) => m.nama,
              optionsBuilder: (v) {
                final kata = v.text.trim().toLowerCase();
                if (kata.isEmpty) return const Iterable<Makanan>.empty();
                return widget.daftar.where(
                  (m) => m.namaId.toLowerCase().contains(kata) || m.namaEn.toLowerCase().contains(kata),
                );
              },
              fieldViewBuilder: (_, controller, fokus, _) => TextField(
                controller: controller,
                focusNode: fokus,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                decoration: InputDecoration(hintText: Teks.t('nama_makanan'), border: InputBorder.none, isDense: true),
              ),
            ),
          ),
          SizedBox(
            width: 84,
            child: TextField(
              controller: b.gram,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: '0 gr',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFD5D5D5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Warna.hijau, width: 2),
                ),
              ),
            ),
          ),
          if (_baris.length > 1)
            IconButton(
              onPressed: () {
                final hapus = _baris[i];
                setState(() => _baris.removeAt(i));
                // Dibuang setelah frame supaya TextField-nya sudah lepas dari tree
                WidgetsBinding.instance.addPostFrameCallback((_) => hapus.buang());
              },
              icon: const Icon(Icons.close_rounded, size: 18, color: Warna.abuTua),
            ),
        ],
      ),
    );
  }

  Widget _mini(IconData ikon, String label, VoidCallback onTap) => BouncyTap(
    onTap: onTap,
    child: Column(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: Warna.hijauTua, borderRadius: BorderRadius.circular(14)),
          child: Icon(ikon, color: Colors.white),
        ),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
      ],
    ),
  );

  // Hasil setelah tersimpan: total kalori, komposisi makro, rincian tiap bahan
  Widget _ringkasan(HasilMakan h) {
    final total = h.karbo * 4 + h.lemak * 9 + h.protein * 4;
    int bagi(double kalori) => total <= 0 ? 1 : (kalori / total * 100).round().clamp(1, 100);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${h.kalori}', style: AppTheme.judul(54, warna: Warna.biru)),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(Teks.t('kkal'), style: AppTheme.judul(22, warna: Warna.abuTua)),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: bagi(h.karbo * 4),
                        child: const ColoredBox(color: Warna.emas),
                      ),
                      Expanded(
                        flex: bagi(h.lemak * 9),
                        child: const ColoredBox(color: Warna.hijau),
                      ),
                      Expanded(
                        flex: bagi(h.protein * 4),
                        child: const ColoredBox(color: Warna.biru),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _legenda(Warna.emas, '${Teks.t('karbo')} ${h.karbo.round()} g'),
                  _legenda(Warna.hijau, '${Teks.t('lemak')} ${h.lemak.round()} g'),
                  _legenda(Warna.biru, '${Teks.t('protein')} ${h.protein.round()} g'),
                ],
              ),
              const SizedBox(height: 14),
              for (final i in h.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${i.nama}  ·  ${i.gram} gr',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFD5D5D5)),
                        ),
                        child: Text(
                          '${i.kalori} ${Teks.t('kkal')}',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              if (h.koin > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    '🪙 ${Teks.t('dapat_koin', {'n': '${h.koin}'})}',
                    style: const TextStyle(color: Warna.hijauTua, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 18, top: 6),
          child: ElevatedButton(onPressed: () => Navigator.pop(context), child: Text(Teks.t('selesai'))),
        ),
      ],
    );
  }

  Widget _legenda(Color warna, String teks) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(teks, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
    ],
  );
}
