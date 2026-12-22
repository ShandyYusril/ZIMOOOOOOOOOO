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

$ada = ambilSatu("SELECT id FROM instan_suka WHERE instan_id = ? AND user_id = ? LIMIT 1", "ii", $id, $userId);
if ($ada) {
    jalankan("DELETE FROM instan_suka WHERE id = ?", "i", (int) $ada["id"]);
    $suka = false;
} else {
    jalankan("INSERT IGNORE INTO instan_suka (instan_id, user_id) VALUES (?, ?)", "ii", $id, $userId);
    $suka = true;
}
$jumlah = (int) (ambilSatu("SELECT COUNT(*) AS n FROM instan_suka WHERE instan_id = ?", "i", $id)["n"] ?? 0);
kirim(["success" => true, "suka" => $suka, "jumlah" => $jumlah]);
