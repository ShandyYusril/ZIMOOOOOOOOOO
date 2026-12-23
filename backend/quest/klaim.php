<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/quest.php";
include "../helpers/streak.php";

$userId = wajibLogin();
$questId = (int) (ambilInput()["quest_id"] ?? 0);

$quest = ambilSatu("SELECT kode, target, hadiah FROM quest WHERE id = ?", "i", $questId);
if (!$quest) {
    kirim(["success" => false, "message" => "Quest tidak ditemukan"], 404);
}
if (progresQuest($userId, $quest["kode"]) < $quest["target"]) {
    kirim(["success" => false, "message" => "Quest belum selesai"], 400);
}
if (ambilSatu("SELECT id FROM quest_klaim WHERE user_id = ? AND quest_id = ? AND tanggal = CURRENT_DATE", "ii", $userId, $questId)) {
    kirim(["success" => false, "message" => "Hadiah sudah diambil"], 409);
}

jalankan("INSERT INTO quest_klaim (user_id, quest_id, tanggal) VALUES (?, ?, CURRENT_DATE)", "ii", $userId, $questId);
tambahKoin($userId, (int) $quest["hadiah"]);
catatStreak($userId);

kirim(["success" => true, "message" => "Hadiah diambil", "koin_didapat" => (int) $quest["hadiah"], "user" => dataUser($userId)]);
