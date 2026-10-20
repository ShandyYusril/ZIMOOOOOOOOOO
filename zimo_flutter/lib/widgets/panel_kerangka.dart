import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Buka panel geser-dari-bawah (Makan, Toko, dll) di atas beranda. Return nilai dari Navigator.pop
Future<T?> bukaPanel<T>(BuildContext context, Widget panel) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black38,
    builder: (_) => panel,
  );
}

// Kerangka panel: badan berwarna melengkung, lencana ikon di tengah atas, label judul miring
class PanelKerangka extends StatelessWidget {
  final Color warna;
  final Color warnaLencana;
  final Color warnaLabel;
  final Color warnaTeksLabel;
  final Color warnaPanah;
  final Color warnaTepi;
  final IconData ikon;
  final Color warnaIkon;
  final String judul;
  final Widget child;
  final double tinggi;

  const PanelKerangka({
    super.key,
    required this.warna,
    required this.warnaLencana,
    required this.warnaLabel,
    required this.warnaTeksLabel,
    required this.ikon,
    required this.judul,
    required this.child,
    this.warnaIkon = Colors.white,
    this.warnaPanah = Colors.white,
    this.warnaTepi = Colors.white,
    this.tinggi = 0.76,
  });

  @override
  Widget build(BuildContext context) {
    final tinggiPanel = MediaQuery.sizeOf(context).height * tinggi;
    return SizedBox(
      height: tinggiPanel + 46,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: 46,
            child: Container(
              decoration: BoxDecoration(
                color: warna,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(38)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.chevron_left_rounded, color: warnaPanah, size: 34),
                      ),
                      const Spacer(),
                    ],
                  ),
                  Transform.rotate(
                    angle: -0.03,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
                      color: warnaLabel,
                      child: Text(judul, style: AppTheme.judul(30, warna: warnaTeksLabel)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: warnaLencana,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: warnaTepi, width: 5),
                ),
                child: Icon(ikon, size: 52, color: warnaIkon),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
