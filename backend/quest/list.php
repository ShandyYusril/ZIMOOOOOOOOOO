<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/quest.php";

$userId = wajibLogin();
$data = ambilSemua("SELECT id, kode, judul_id, judul_en, target, hadiah FROM quest ORDER BY id");
foreach ($data as &$q) {
    $q["id"] = (int) $q["id"];
    $q["target"] = (int) $q["target"];
    $q["hadiah"] = (int) $q["hadiah"];
    $q["progres"] = min(progresQuest($userId, $q["kode"]), $q["target"]);
    $q["diklaim"] = (bool) ambilSatu("SELECT id FROM quest_klaim WHERE user_id = ? AND quest_id = ? AND tanggal = CURRENT_DATE", "ii", $userId, $q["id"]);
    $q["manual"] = in_array($q["kode"], ["tidur", "air", "manis"]);
}

kirim(["success" => true, "data" => $data]);
