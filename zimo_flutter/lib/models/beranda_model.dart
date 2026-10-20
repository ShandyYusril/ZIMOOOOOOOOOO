import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'survei_model.dart';
import 'user_model.dart';

class Asupan {
  final double energi, protein, lemak, karbo;
  Asupan({required this.energi, required this.protein, required this.lemak, required this.karbo});
}

class BerandaModel {
  final UserModel user;
  final SurveiModel? survei;
  final bool perluSurvei;
  final int intervalSurvei;
  final Asupan asupan;
  final List<Color>? latar;
  final List<({String kode, String posisi})> baju;

  BerandaModel({
    required this.user,
    required this.survei,
    required this.perluSurvei,
    required this.intervalSurvei,
    required this.asupan,
    required this.latar,
    required this.baju,
  });

  factory BerandaModel.fromJson(Map<String, dynamic> json) {
    final a = json['asupan'];
    final latar = json['latar'] as String;
    return BerandaModel(
      user: UserModel.fromJson(json['user']),
      survei: json['survei'] == null ? null : SurveiModel.fromJson(json['survei']),
      perluSurvei: json['perlu_survei'],
      intervalSurvei: json['interval_survei'],
      asupan: Asupan(
        energi: (a['energi'] as num).toDouble(),
        protein: (a['protein'] as num).toDouble(),
        lemak: (a['lemak'] as num).toDouble(),
        karbo: (a['karbo'] as num).toDouble(),
      ),
      latar: latar.isEmpty ? null : latar.split(',').map(Warna.hex).toList(),
      baju: (json['baju'] as List).map((b) => (kode: b['kode'] as String, posisi: b['posisi'] as String)).toList(),
    );
  }
}
