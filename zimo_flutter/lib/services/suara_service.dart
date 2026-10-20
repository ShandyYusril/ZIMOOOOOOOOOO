import 'package:audioplayers/audioplayers.dart';

// Backsound (looping) dan suara klik
class SuaraService {
  static final _musik = AudioPlayer();
  static final _klik = AudioPlayer();
  static bool _musikAktif = false;

  static Future<void> mulaiMusik() async {
    if (_musikAktif) return;
    _musikAktif = true;
    try {
      // Tanpa rebut audio focus, supaya suara klik tidak mematikan backsound
      await AudioPlayer.global.setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build());
      await _musik.setReleaseMode(ReleaseMode.loop);
      await _musik.setVolume(0.4);
      await _musik.play(AssetSource('sounds/backsound.mp3'));
    } catch (_) {
      _musikAktif = false;
    }
  }

  static Future<void> jedaMusik() async {
    if (_musikAktif) await _musik.pause();
  }

  static Future<void> lanjutMusik() async {
    if (_musikAktif) await _musik.resume();
  }

  static Future<void> bunyiKlik() async {
    try {
      await _klik.stop();
      await _klik.play(AssetSource('sounds/klik.wav'), volume: 0.8, mode: PlayerMode.lowLatency);
    } catch (_) {}
  }
}
