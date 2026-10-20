import 'package:flutter/material.dart';
import '../data/teks_data.dart';
import '../theme/app_theme.dart';

// Memuat data async generik (loading, error + coba lagi). Data lama tetap tampil selama memuat ulang.
// builder menerima muatUlang untuk dipanggil setelah data berubah. Dipakai di dalam panel/halaman
class MuatData<T> extends StatefulWidget {
  final Future<T> Function() ambil;
  final Widget Function(T data, Future<void> Function() muatUlang) builder;
  final Color warnaLoading;
  const MuatData({super.key, required this.ambil, required this.builder, this.warnaLoading = Warna.hijauTua});

  @override
  State<MuatData<T>> createState() => _MuatDataState<T>();
}

class _MuatDataState<T> extends State<MuatData<T>> {
  late Future<T> _future = widget.ambil();
  T? _data;
  bool _ada = false;

  Future<void> _muatUlang() async {
    final f = widget.ambil();
    setState(() {
      _future = f;
    });
    try {
      await f;
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.done && !snap.hasError) {
          _data = snap.data;
          _ada = true;
        }
        if (_ada) return widget.builder(_data as T, _muatUlang);
        if (!snap.hasError) return Center(child: CircularProgressIndicator(color: widget.warnaLoading));
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 64, color: Warna.hijau),
                const SizedBox(height: 12),
                Text(
                  '${snap.error}'.replaceFirst('Exception: ', ''),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _muatUlang, child: Text(Teks.t('coba_lagi'))),
              ],
            ),
          ),
        );
      },
    );
  }
}
