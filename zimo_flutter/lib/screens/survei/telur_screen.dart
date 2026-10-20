import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import '../../data/teks_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/tombol_lanjut.dart';

// Telur Zimo bergoyang; tekan Lanjut memutar video telur pecah lalu masuk beranda
class TelurScreen extends StatefulWidget {
  const TelurScreen({super.key});

  @override
  State<TelurScreen> createState() => _TelurScreenState();
}

class _TelurScreenState extends State<TelurScreen> {
  VideoPlayerController? _video;
  bool _putar = false;

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  void _keHome() {
    if (mounted) context.go('/home');
  }

  Future<void> _tetas() async {
    setState(() => _putar = true);
    try {
      final video = VideoPlayerController.asset('assets/videos/pecah_telur.mp4');
      _video = video;
      await video.initialize();
      video.addListener(() {
        if (video.value.position >= video.value.duration) _keHome();
      });
      setState(() {});
      await video.play();
    } catch (_) {
      _keHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    if (_putar) {
      return Scaffold(
        backgroundColor: Warna.krem,
        body: Center(
          child: video != null && video.value.isInitialized
              ? GestureDetector(
                  onTap: _keHome,
                  child: AspectRatio(aspectRatio: video.value.aspectRatio, child: VideoPlayer(video)),
                )
              : const CircularProgressIndicator(color: Warna.hijau),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(Teks.t('siap_bertemu'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w700, height: 1.3)),
            ),
            Expanded(
              child: Center(
                child: Image.asset('assets/images/telur.png', height: 260)
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .rotate(begin: -0.02, end: 0.02, duration: 600.ms, curve: Curves.easeInOut),
              ),
            ),
            TombolLanjut(onTap: _tetas),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
