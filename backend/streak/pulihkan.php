<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/streak.php";

$userId = wajibLogin();
$streak = dataStreak($userId);
if (!$streak["bisa_pulihkan"]) {
    kirim(["success" => false, "message" => "Streak belum bisa dipulihkan"], 400);
}

$biaya = 500;
$stmt = jalankan("UPDATE users SET koin = koin - ? WHERE id = ? AND koin >= ?", "iii", $biaya, $userId, $biaya);
if (mysqli_stmt_affected_rows($stmt) !== 1) {
    kirim(["success" => false, "message" => "Koin tidak cukup untuk memulihkan streak"], 400);
}

$kemarin = date("Y-m-d", strtotime("-1 day"));
jalankan("INSERT INTO catatan_harian (user_id, tanggal, jenis, jumlah) VALUES (?, ?, 'streak', 1)", "is", $userId, $kemarin);
catatStreak($userId);
kirim(["success" => true, "streak" => dataStreak($userId), "koin_didapat" => 0, "user" => dataUser($userId)]);
