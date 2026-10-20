<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

wajibLogin();
$data = ambilSemua("SELECT id, ikon, judul_id, judul_en, isi_id, isi_en, fakta FROM informasi ORDER BY id");
foreach ($data as &$i) {
    $i["fakta"] = (bool) $i["fakta"];
}

kirim(["success" => true, "data" => $data]);
