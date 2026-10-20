<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/gizi.php";

$userId = wajibLogin();
$baris = ambilSemua("SELECT * FROM survei WHERE user_id = ? ORDER BY id DESC LIMIT 30", "i", $userId);

kirim(["success" => true, "data" => array_map("dataSurvei", $baris)]);
