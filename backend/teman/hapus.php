<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$input = ambilInput();
$temanId = (int) ($input["teman_id"] ?? 0);
if ($temanId <= 0) {
    kirim(["success" => false, "message" => "Teman tidak valid"], 400);
}
jalankan(
    "DELETE FROM pertemanan WHERE (pengirim_id = ? AND penerima_id = ?) OR (pengirim_id = ? AND penerima_id = ?)",
    "iiii",
    $userId, $temanId, $temanId, $userId
);
kirim(["success" => true]);
