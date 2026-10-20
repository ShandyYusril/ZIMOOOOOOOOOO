import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Pemilih angka putar (usia, tinggi, berat): angka tengah besar hijau, tetangganya makin pudar
class RodaAngka extends StatefulWidget {
  final int min;
  final int max;
  final int awal;
  final ValueChanged<int> onChanged;
  const RodaAngka({super.key, required this.min, required this.max, required this.awal, required this.onChanged});

  @override
  State<RodaAngka> createState() => _RodaAngkaState();
}

class _RodaAngkaState extends State<RodaAngka> {
  late final _controller = FixedExtentScrollController(initialItem: widget.awal - widget.min);
  late int _terpilih = widget.awal - widget.min;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 330,
      width: 220,
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: 66,
        diameterRatio: 3,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (i) {
          setState(() => _terpilih = i);
          widget.onChanged(widget.min + i);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: widget.max - widget.min + 1,
          builder: (_, i) {
            final jarak = (i - _terpilih).abs();
            final (ukuran, warna) = switch (jarak) {
              0 => (62.0, Warna.hijau),
              1 => (44.0, const Color(0xFFB0AFA6)),
              _ => (34.0, const Color(0xFFE6E4DA)),
            };
            return Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                style: AppTheme.judul(ukuran, warna: warna),
                child: Text('${widget.min + i}'),
              ),
            );
          },
        ),
      ),
    );
  }
}
