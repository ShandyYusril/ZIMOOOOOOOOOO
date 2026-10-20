import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Kolom isian abu berbentuk pil ("Tulis disini...")
class IsianPill extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? tipe;
  final int? maksHuruf;
  final bool rahasia;
  final ValueChanged<String>? onChanged;
  const IsianPill({super.key, required this.controller, required this.hint, this.tipe, this.maksHuruf, this.rahasia = false, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: tipe,
      obscureText: rahasia,
      maxLength: maksHuruf,
      onChanged: onChanged,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Warna.teks),
      decoration: InputDecoration(
        counterText: '',
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Warna.abuTua),
        filled: true,
        fillColor: Warna.abu,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(23), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(23), borderSide: const BorderSide(color: Warna.hijau, width: 2)),
      ),
    );
  }
}
