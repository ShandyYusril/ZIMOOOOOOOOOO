<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$input = ambilInput();
$temanId = (int) ($input["teman_id"] ?? 0);
$terima = ($input["terima"] ?? false) === true;
if ($temanId <= 0) {
    kirim(["success" => false, "message" => "Permintaan tidak valid"], 400);
}
$permintaan = ambilSatu(
    "SELECT id FROM pertemanan WHERE pengirim_id = ? AND penerima_id = ? AND status = 'menunggu' LIMIT 1",
    "ii",
    $temanId, $userId
);
if (!$permintaan) {
    kirim(["success" => false, "message" => "Permintaan pertemanan tidak ditemukan"], 404);
}
if ($terima) {
    jalankan("UPDATE pertemanan SET status = 'diterima' WHERE id = ?", "i", (int) $permintaan["id"]);
} else {
    jalankan("DELETE FROM pertemanan WHERE id = ?", "i", (int) $permintaan["id"]);
}
kirim(["success" => true, "status" => $terima ? "teman" : "ditolak"]);
