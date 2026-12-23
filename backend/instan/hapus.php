<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$input = ambilInput();
$id = (int) ($input["id"] ?? 0);
$row = ambilSatu("SELECT id, user_id, foto FROM instan WHERE id = ?", "i", $id);
if (!$row || (int) $row["user_id"] !== (int) $userId) {
    kirim(["success" => false, "message" => "Instan tidak ditemukan"], 404);
}

jalankan("DELETE FROM instan_item WHERE instan_id = ?", "i", $id);
jalankan("DELETE FROM instan_suka WHERE instan_id = ?", "i", $id);
jalankan("DELETE FROM instan_dilihat WHERE instan_id = ?", "i", $id);
if (ZIMO_DB_DRIVER === "pgsql") {
    jalankan("DELETE FROM instan_foto WHERE instan_id = ?", "i", $id);
}
jalankan("DELETE FROM instan WHERE id = ?", "i", $id);
$foto = (string) $row["foto"];
if (strpos($foto, "uploads/instan/") === 0) {
    $path = __DIR__ . "/../" . $foto;
    if (is_file($path)) @unlink($path);
}
kirim(["success" => true]);
