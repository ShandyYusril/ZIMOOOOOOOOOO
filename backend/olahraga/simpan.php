<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$userId = wajibLogin();
$input = ambilInput();
$olahragaId = (int) ($input["olahraga_id"] ?? 0);
$menit = (int) ($input["menit"] ?? 0);

$olahraga = ambilSatu("SELECT met FROM olahraga WHERE id = ?", "i", $olahragaId);
if (!$olahraga || $menit < 1 || $menit > 600) {
    kirim(["success" => false, "message" => "Pilih olahraga dan isi durasi (1-600 menit)"], 400);
}

// Kalori terbakar = MET x berat badan (kg) x jam; berat dari survei terakhir (default 60)
$survei = ambilSatu("SELECT berat FROM survei WHERE user_id = ? ORDER BY id DESC LIMIT 1", "i", $userId);
$kalori = (int) round($olahraga["met"] * ($survei["berat"] ?? 60) * $menit / 60);

jalankan("INSERT INTO olahraga_log (user_id, olahraga_id, menit, kalori) VALUES (?, ?, ?, ?)", "iiii", $userId, $olahragaId, $menit, $kalori);
$koin = min($menit * 20, 1000);
tambahKoin($userId, $koin);

kirim(["success" => true, "message" => "Olahraga tercatat", "kalori" => $kalori, "koin_didapat" => $koin, "user" => dataUser($userId)], 201);
