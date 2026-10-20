class UserModel {
  final int id;
  final String nama;
  final String email;
  final String namaKarakter;
  final int koin;
  final bool punyaPassword; // false = akun Google yang belum membuat password

  UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.namaKarakter,
    required this.koin,
    required this.punyaPassword,
  });

  // Nama karakter terisi saat survei pertama selesai
  bool get sudahSurvei => namaKarakter.isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: int.parse(json['id'].toString()),
    nama: json['nama'],
    email: json['email'],
    namaKarakter: json['nama_karakter'] ?? '',
    koin: int.parse(json['koin'].toString()),
    punyaPassword: json['punya_password'] ?? true,
  );
}
