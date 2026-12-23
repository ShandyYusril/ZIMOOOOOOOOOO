<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$userId = wajibLogin();
$data = ambilSemua("SELECT id, jenis, menu, kalori, protein, lemak, karbo, created_at FROM makan WHERE user_id = ? AND DATE(created_at) = CURRENT_DATE ORDER BY id DESC", "i", $userId);
foreach ($data as &$m) {
    $m["id"] = (int) $m["id"];
    $m["kalori"] = (int) $m["kalori"];
    foreach (["protein", "lemak", "karbo"] as $k) {
        $m[$k] = (float) $m[$k];
    }
    $m["items"] = ambilSemua("SELECT nama, gram, kalori FROM makan_item WHERE makan_id = ?", "i", $m["id"]);
}

kirim(["success" => true, "data" => $data]);
