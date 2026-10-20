import '../data/teks_data.dart';

class Olahraga {
  final int id;
  final String namaId, namaEn, ikon;
  Olahraga({required this.id, required this.namaId, required this.namaEn, required this.ikon});

  String get nama => Teks.pilih(namaId, namaEn);

  factory Olahraga.fromJson(Map<String, dynamic> json) =>
      Olahraga(id: json['id'], namaId: json['nama_id'], namaEn: json['nama_en'], ikon: json['ikon']);
}

class Informasi {
  final int id;
  final String ikon, judulId, judulEn, isiId, isiEn;
  final bool fakta;

  Informasi({
    required this.id,
    required this.ikon,
    required this.judulId,
    required this.judulEn,
    required this.isiId,
    required this.isiEn,
    required this.fakta,
  });

  String get judul => Teks.pilih(judulId, judulEn);
  String get isi => Teks.pilih(isiId, isiEn);

  factory Informasi.fromJson(Map<String, dynamic> json) => Informasi(
    id: json['id'],
    ikon: json['ikon'],
    judulId: json['judul_id'],
    judulEn: json['judul_en'],
    isiId: json['isi_id'],
    isiEn: json['isi_en'],
    fakta: json['fakta'],
  );
}

class Quest {
  final int id, target, progres, hadiah;
  final String kode, judulId, judulEn;
  final bool diklaim, manual;

  Quest({
    required this.id,
    required this.target,
    required this.progres,
    required this.hadiah,
    required this.kode,
    required this.judulId,
    required this.judulEn,
    required this.diklaim,
    required this.manual,
  });

  String get judul => Teks.pilih(judulId, judulEn);
  bool get selesai => progres >= target;

  factory Quest.fromJson(Map<String, dynamic> json) => Quest(
    id: json['id'],
    target: json['target'],
    progres: json['progres'],
    hadiah: json['hadiah'],
    kode: json['kode'],
    judulId: json['judul_id'],
    judulEn: json['judul_en'],
    diklaim: json['diklaim'],
    manual: json['manual'],
  );
}

// Item toko: jenis 'latar' (warna gradasi) atau 'baju' (digambar kode di baju_painter.dart sesuai kode)
class ItemToko {
  final int id, harga;
  final String jenis, kode, namaId, namaEn, warna, posisi;
  final bool dimiliki, dipakai;

  ItemToko({
    required this.id,
    required this.harga,
    required this.jenis,
    required this.namaId,
    required this.namaEn,
    required this.kode,
    required this.warna,
    required this.posisi,
    required this.dimiliki,
    required this.dipakai,
  });

  String get nama => Teks.pilih(namaId, namaEn);

  factory ItemToko.fromJson(Map<String, dynamic> json) => ItemToko(
    id: json['id'],
    harga: json['harga'],
    jenis: json['jenis'],
    namaId: json['nama_id'],
    namaEn: json['nama_en'],
    kode: json['kode'],
    warna: json['warna'],
    posisi: json['posisi'],
    dimiliki: json['dimiliki'],
    dipakai: json['dipakai'],
  );
}
