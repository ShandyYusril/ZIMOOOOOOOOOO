<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$userId = wajibLogin();
$jenis = $_GET["jenis"] ?? "latar";

$data = ambilSemua(
    "SELECT i.id, i.jenis, i.kode, i.nama_id, i.nama_en, i.warna, i.posisi, i.harga, u.id IS NOT NULL AS dimiliki, COALESCE(u.dipakai, 0) AS dipakai
     FROM item i LEFT JOIN item_user u ON u.item_id = i.id AND u.user_id = ?
     WHERE i.jenis = ? ORDER BY i.id",
    "is",
    $userId,
    $jenis
);
foreach ($data as &$i) {
    $i["id"] = (int) $i["id"];
    $i["harga"] = (int) $i["harga"];
    $i["dimiliki"] = (bool) $i["dimiliki"];
    $i["dipakai"] = (bool) $i["dipakai"];
}

kirim(["success" => true, "data" => $data]);
