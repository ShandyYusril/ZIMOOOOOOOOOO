import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Baris atas layar survei: panah kembali + bar progres dengan kepala Zimo di ujungnya
class BarSurvei extends StatelessWidget {
  final double progres;
  final VoidCallback? onKembali;
  const BarSurvei({super.key, required this.progres, this.onKembali});

  @override
  Widget build(BuildContext context) {
    const kepala = 40.0;
    return Row(
      children: [
        IconButton(
          onPressed: onKembali,
          icon: const Icon(Icons.chevron_left_rounded, color: Warna.hijauTua, size: 34),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, c) {
              final lebar = c.maxWidth - kepala;
              return SizedBox(
                height: kepala,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Warna.hijau, width: 2),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                      width: kepala / 2 + lebar * progres.clamp(0, 1),
                      height: 16,
                      decoration: BoxDecoration(color: Warna.hijau, borderRadius: BorderRadius.circular(8)),
                    ),
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                      left: lebar * progres.clamp(0, 1),
                      child: Container(
                        width: kepala,
                        height: kepala,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Warna.kuning.withValues(alpha: 0.7),
                          border: Border.all(color: Warna.hijau, width: 2),
                        ),
                        child: ClipOval(
                          child: Image.asset('assets/images/zimo_normal.png', fit: BoxFit.cover, alignment: Alignment.topCenter),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 20),
      ],
    );
  }
}
