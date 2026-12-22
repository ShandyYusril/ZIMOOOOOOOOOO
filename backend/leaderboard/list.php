<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$userId = wajibLogin();
$data = ambilSemua("SELECT id, nama, nama_karakter, koin FROM users ORDER BY koin DESC, id ASC LIMIT 20");
$peringkat = (int) ambilSatu("SELECT COUNT(*) + 1 AS peringkat FROM users u JOIN users saya ON saya.id = ? WHERE u.koin > saya.koin", "i", $userId)["peringkat"];
$hasil = [];
foreach ($data as $i => $baris) {
    $hasil[] = [
        "peringkat" => $i + 1,
        "nama" => $baris["nama"],
        "nama_karakter" => $baris["nama_karakter"] ?: $baris["nama"],
        "poin" => (int) $baris["koin"],
        "saya" => (int) $baris["id"] === $userId,
    ];
}

kirim(["success" => true, "data" => $hasil, "peringkat_saya" => $peringkat]);
