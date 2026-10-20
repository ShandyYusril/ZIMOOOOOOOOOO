<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

wajibLogin();
$data = ambilSemua("SELECT id, nama_id, nama_en, ikon, met FROM olahraga ORDER BY id");
foreach ($data as &$o) {
    $o["met"] = (float) $o["met"];
}

kirim(["success" => true, "data" => $data]);
