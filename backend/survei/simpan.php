<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/gizi.php";

$userId = wajibLogin();
$input = ambilInput();
$namaKarakter = trim($input["nama_karakter"] ?? "");
$usia = (int) ($input["usia"] ?? 0);
$gender = $input["gender"] ?? "";
$tinggi = (int) ($input["tinggi"] ?? 0);
$berat = (float) ($input["berat"] ?? 0);
$aktivitas = $input["aktivitas"] ?? "";
$alergi = trim($input["alergi"] ?? "");
$kesemutan = !empty($input["kesemutan"]) ? 1 : 0;
$kulitKering = !empty($input["kulit_kering"]) ? 1 : 0;
$sayur = $input["sayur"] ?? "";
$minuman = $input["minuman"] ?? "";

$pilihan = ["setiap", "3x", "seminggu", "sebulan"];
if ($usia < 5 || $usia > 100 || $tinggi < 80 || $tinggi > 230 || $berat < 15 || $berat > 300 ||
    !in_array($gender, ["L", "P"]) || !in_array($aktivitas, ["ringan", "sedang", "berat"]) ||
    !in_array($sayur, $pilihan) || !in_array($minuman, $pilihan)) {
    kirim(["success" => false, "message" => "Data survei tidak valid"], 400);
}

// Nama karakter diisi saat survei pertama, survei berikutnya memakai nama yang sama
if ($namaKarakter !== "") {
    jalankan("UPDATE users SET nama_karakter = ? WHERE id = ?", "si", mb_substr($namaKarakter, 0, 20), $userId);
}

$imt = hitungImt($berat, $tinggi);
$status = statusImt($imt);
$risiko = risikoAnemia($gender, $kesemutan, $kulitKering, $sayur, $minuman);

jalankan(
    "INSERT INTO survei (user_id, usia, gender, tinggi, berat, aktivitas, alergi, kesemutan, kulit_kering, sayur, minuman, risiko_anemia, imt, status)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
    "iisidssiissids",
    $userId, $usia, $gender, $tinggi, $berat, $aktivitas, $alergi, $kesemutan, $kulitKering, $sayur, $minuman, $risiko, $imt, $status
);
$id = mysqli_insert_id($koneksi);

kirim([
    "success" => true,
    "message" => "Survei tersimpan",
    "survei" => dataSurvei(ambilSatu("SELECT * FROM survei WHERE id = ?", "i", $id)),
    "user" => dataUser($userId),
], 201);
