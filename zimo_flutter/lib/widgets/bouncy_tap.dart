import 'package:flutter/material.dart';

// Widget apa pun jadi bisa diketuk dengan efek menyusut-membal
class BouncyTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const BouncyTap({super.key, required this.child, this.onTap});

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap> {
  bool _ditekan = false;

  void _set(bool nilai) => setState(() => _ditekan = nilai);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _ditekan ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
