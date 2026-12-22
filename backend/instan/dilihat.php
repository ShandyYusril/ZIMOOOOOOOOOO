<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$input = ambilInput();
$id = (int) ($input["id"] ?? 0);
$row = instanBolehDilihat($id, $userId);
if (!$row) {
    kirim(["success" => false, "message" => "Instan tidak ditemukan"], 404);
}
jalankan("INSERT IGNORE INTO instan_dilihat (instan_id, user_id) VALUES (?, ?)", "ii", $id, $userId);
$jumlah = (int) (ambilSatu("SELECT COUNT(*) AS n FROM instan_dilihat WHERE instan_id = ?", "i", $id)["n"] ?? 0);
kirim(["success" => true, "dilihat" => $jumlah]);
