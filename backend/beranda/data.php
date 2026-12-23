<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/gizi.php";

$userId = wajibLogin();

$baris = ambilSatu("SELECT * FROM survei WHERE user_id = ? ORDER BY id DESC LIMIT 1", "i", $userId);
$survei = $baris ? dataSurvei($baris) : null;

$asupan = ambilSatu(
    "SELECT COALESCE(SUM(kalori), 0) AS energi, COALESCE(SUM(protein), 0) AS protein, COALESCE(SUM(lemak), 0) AS lemak, COALESCE(SUM(karbo), 0) AS karbo
     FROM makan WHERE user_id = ? AND DATE(created_at) = CURRENT_DATE",
    "i",
    $userId
);

// Item yang sedang dipakai: 1 latar + baju/aksesori
$dipakai = ambilSemua("SELECT i.jenis, i.kode, i.warna, i.posisi FROM item_user u JOIN item i ON i.id = u.item_id WHERE u.user_id = ? AND u.dipakai = 1", "i", $userId);
$latar = "";
$baju = [];
foreach ($dipakai as $d) {
    $d["jenis"] === "latar" ? $latar = $d["warna"] : $baju[] = ["kode" => $d["kode"], "posisi" => $d["posisi"]];
}

kirim([
    "success" => true,
    "user" => dataUser($userId),
    "survei" => $survei,
    "perlu_survei" => !$survei || $survei["hari_lalu"] >= HARI_SURVEI_ULANG,
    "interval_survei" => HARI_SURVEI_ULANG,
    "asupan" => [
        "energi" => (int) $asupan["energi"],
        "protein" => (float) $asupan["protein"],
        "lemak" => (float) $asupan["lemak"],
        "karbo" => (float) $asupan["karbo"],
    ],
    "latar" => $latar,
    "baju" => $baju,
]);
