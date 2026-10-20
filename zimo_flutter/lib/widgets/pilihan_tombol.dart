import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'bouncy_tap.dart';

// Satu pilihan jawaban berbentuk pil: hijau muda saat dipilih, abu saat tidak
class PilihanTombol extends StatelessWidget {
  final String teks;
  final bool dipilih;
  final VoidCallback onTap;
  final Widget? depan;
  const PilihanTombol({super.key, required this.teks, required this.dipilih, required this.onTap, this.depan});

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: dipilih ? Warna.limau : Warna.abu,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: dipilih ? Warna.hijau : Colors.transparent, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (depan != null) ...[depan!, const SizedBox(width: 12)],
            Flexible(
              child: Text(teks, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
