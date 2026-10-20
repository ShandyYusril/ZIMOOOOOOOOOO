import 'package:flutter/material.dart';
import '../data/teks_data.dart';

// Tombol hijau bulat "Lanjut >" di bawah layar survei
class TombolLanjut extends StatelessWidget {
  final VoidCallback? onTap;
  final String? teks;
  final bool loading;
  const TombolLanjut({super.key, required this.onTap, this.teks, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onTap,
      child: loading
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
          : Text('${teks ?? Teks.t('lanjut')}  ›'),
    );
  }
}
