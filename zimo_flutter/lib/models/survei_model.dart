class Kebutuhan {
  final int energi, protein, lemak, karbo;
  Kebutuhan({required this.energi, required this.protein, required this.lemak, required this.karbo});

  factory Kebutuhan.fromJson(Map<String, dynamic> json) =>
      Kebutuhan(energi: json['energi'], protein: json['protein'], lemak: json['lemak'], karbo: json['karbo']);
}

class SurveiModel {
  final int id, usia, tinggi, ideal, hariLalu;
  final double berat, imt;
  final String gender, aktivitas, alergi, sayur, minuman, status;
  final bool kesemutan, kulitKering, risikoAnemia;
  final Kebutuhan kebutuhan;
  final DateTime createdAt;

  SurveiModel({
    required this.id,
    required this.usia,
    required this.tinggi,
    required this.ideal,
    required this.hariLalu,
    required this.berat,
    required this.imt,
    required this.gender,
    required this.aktivitas,
    required this.alergi,
    required this.sayur,
    required this.minuman,
    required this.status,
    required this.kesemutan,
    required this.kulitKering,
    required this.risikoAnemia,
    required this.kebutuhan,
    required this.createdAt,
  });

  factory SurveiModel.fromJson(Map<String, dynamic> json) => SurveiModel(
    id: json['id'],
    usia: json['usia'],
    tinggi: json['tinggi'],
    ideal: json['ideal'],
    hariLalu: json['hari_lalu'],
    berat: (json['berat'] as num).toDouble(),
    imt: (json['imt'] as num).toDouble(),
    gender: json['gender'],
    aktivitas: json['aktivitas'],
    alergi: json['alergi'],
    sayur: json['sayur'],
    minuman: json['minuman'],
    status: json['status'],
    kesemutan: json['kesemutan'],
    kulitKering: json['kulit_kering'],
    risikoAnemia: json['risiko_anemia'],
    kebutuhan: Kebutuhan.fromJson(json['kebutuhan']),
    createdAt: DateTime.parse(json['created_at'].toString().replaceFirst(' ', 'T')),
  );
}
