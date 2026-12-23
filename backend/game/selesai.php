<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/streak.php";

$userId = wajibLogin();
$input = ambilInput();
$skor = max(0, min(10, (int) ($input["skor"] ?? 0)));
catatStreak($userId);

// Hadiah koin hanya untuk 5 permainan pertama tiap hari (150 koin per jawaban benar)
$main = (int) ambilSatu("SELECT COALESCE(SUM(jumlah), 0) AS n FROM catatan_harian WHERE user_id = ? AND tanggal = CURRENT_DATE AND jenis = 'game'", "i", $userId)["n"];
$koin = $main < 5 ? $skor * 150 : 0;
jalankan("INSERT INTO catatan_harian (user_id, tanggal, jenis, jumlah) VALUES (?, CURRENT_DATE, 'game', 1)", "i", $userId);
if ($koin > 0) {
    tambahKoin($userId, $koin);
}

kirim(["success" => true, "koin_didapat" => $koin, "user" => dataUser($userId)]);
