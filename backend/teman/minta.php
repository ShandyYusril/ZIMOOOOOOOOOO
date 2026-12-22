<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$input = ambilInput();
$temanId = (int) ($input["teman_id"] ?? 0);
if ($temanId <= 0 || $temanId === (int) $userId) {
    kirim(["success" => false, "message" => "Pilih pengguna lain"], 400);
}
$teman = ambilSatu("SELECT id FROM users WHERE id = ?", "i", $temanId);
if (!$teman) {
    kirim(["success" => false, "message" => "Pengguna tidak ditemukan"], 404);
}

$status = statusPertemanan($userId, $temanId);
if ($status === "teman" || $status === "menunggu") {
    kirim(["success" => true, "status" => $status]);
}
if ($status === "masuk") {
    jalankan(
        "UPDATE pertemanan SET status = 'diterima' WHERE pengirim_id = ? AND penerima_id = ? AND status = 'menunggu'",
        "ii",
        $temanId, $userId
    );
    kirim(["success" => true, "status" => "teman"]);
}
jalankan("INSERT INTO pertemanan (pengirim_id, penerima_id, status) VALUES (?, ?, 'menunggu')", "ii", $userId, $temanId);
kirim(["success" => true, "status" => "menunggu"]);
