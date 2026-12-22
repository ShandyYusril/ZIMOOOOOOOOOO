<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();

$rows = ambilSemua(
    "SELECT i.* FROM instan i
     WHERE i.created_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
       AND (
         i.user_id = ?
         OR i.user_id IN (
           SELECT IF(p.pengirim_id = ?, p.penerima_id, p.pengirim_id)
           FROM pertemanan p
           WHERE (p.pengirim_id = ? OR p.penerima_id = ?) AND p.status = 'diterima'
         )
       )
     ORDER BY i.created_at DESC
     LIMIT 80",
    "iiii",
    $userId, $userId, $userId, $userId
);

$cerita = array_map(fn($row) => dataInstan($row, $userId), $rows);

kirim([
    "success" => true,
    "cerita" => $cerita,
    "teman" => daftarTeman($userId),
    "permintaan" => daftarPermintaanMasuk($userId),
    "obrolan" => daftarObrolan($userId),
]);
