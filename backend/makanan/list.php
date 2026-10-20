<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

wajibLogin();
$data = ambilSemua("SELECT id, kategori, nama_id, nama_en, ikon, foto, kalori, protein, lemak, karbo FROM makanan ORDER BY id");
foreach ($data as &$m) {
    foreach (["kalori", "protein", "lemak", "karbo"] as $k) {
        $m[$k] = (float) $m[$k];
    }
}

kirim(["success" => true, "data" => $data]);
