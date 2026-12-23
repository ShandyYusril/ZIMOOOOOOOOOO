<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/quest.php";
include "../helpers/streak.php";

$userId = wajibLogin();
$kode = ambilInput()["kode"] ?? "";

// air bisa ditambah satu per satu sampai 8 gelas, tidur & minuman manis cukup sekali per hari
$target = ["tidur" => 1, "air" => 8, "manis" => 1][$kode] ?? 0;
if ($target === 0) {
    kirim(["success" => false, "message" => "Jenis catatan tidak valid"], 400);
}
if (progresQuest($userId, $kode) < $target) {
    jalankan("INSERT INTO catatan_harian (user_id, tanggal, jenis, jumlah) VALUES (?, CURRENT_DATE, ?, 1)", "is", $userId, $kode);
    catatStreak($userId);
}

kirim(["success" => true, "message" => "Tercatat"]);
