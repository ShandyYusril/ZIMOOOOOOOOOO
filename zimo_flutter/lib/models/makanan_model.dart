import '../data/teks_data.dart';

// Satu bahan makanan di database (gizi per 100 gr)
class Makanan {
  final int id;
  final String kategori, namaId, namaEn, ikon, foto;
  final double kalori, protein, lemak, karbo;

  Makanan({
    required this.id,
    required this.kategori,
    required this.namaId,
    required this.namaEn,
    required this.ikon,
    required this.foto,
    required this.kalori,
    required this.protein,
    required this.lemak,
    required this.karbo,
  });

  String get nama => Teks.pilih(namaId, namaEn);

  // Dipakai game: camilan/minuman manis dianggap kurang sehat; Mie & Jus Jeruk ambigu jadi tidak dipakai di game
  static const _kurangSehat = {'Minuman Soda', 'Teh Manis', 'Keripik', 'Coklat', 'Biskuit'};
  bool get sehat => !_kurangSehat.contains(namaId);
  bool get untukGame => !const {'Mie', 'Jus Jeruk'}.contains(namaId);

  factory Makanan.fromJson(Map<String, dynamic> json) => Makanan(
    id: json['id'],
    kategori: json['kategori'],
    namaId: json['nama_id'],
    namaEn: json['nama_en'],
    ikon: json['ikon'],
    foto: json['foto'],
    kalori: (json['kalori'] as num).toDouble(),
    protein: (json['protein'] as num).toDouble(),
    lemak: (json['lemak'] as num).toDouble(),
    karbo: (json['karbo'] as num).toDouble(),
  );
}

// Catatan makan (hari ini)
class CatatanMakan {
  final String jenis, menu;
  final int kalori;
  final double protein, lemak, karbo;
  final List<({String nama, int gram, int kalori})> items;

  CatatanMakan({
    required this.jenis,
    required this.menu,
    required this.kalori,
    required this.protein,
    required this.lemak,
    required this.karbo,
    required this.items,
  });

  factory CatatanMakan.fromJson(Map<String, dynamic> json) => CatatanMakan(
    jenis: json['jenis'],
    menu: json['menu'],
    kalori: json['kalori'],
    protein: (json['protein'] as num).toDouble(),
    lemak: (json['lemak'] as num).toDouble(),
    karbo: (json['karbo'] as num).toDouble(),
    items: (json['items'] as List)
        .map((i) => (nama: i['nama'] as String, gram: i['gram'] as int, kalori: i['kalori'] as int))
        .toList(),
  );
}
