<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
kirim([
    "success" => true,
    "teman" => daftarTeman($userId),
    "permintaan" => daftarPermintaanMasuk($userId),
]);
