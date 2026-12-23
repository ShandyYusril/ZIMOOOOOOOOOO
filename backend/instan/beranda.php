<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();

$batasWaktu = date("Y-m-d H:i:s", time() - 24 * 3600);
$rows = ambilSemua(
    "SELECT i.* FROM instan i
     WHERE i.created_at >= ?
       AND (
         i.user_id = ?
         OR i.user_id IN (
           SELECT CASE WHEN p.pengirim_id = ? THEN p.penerima_id ELSE p.pengirim_id END
           FROM pertemanan p
           WHERE (p.pengirim_id = ? OR p.penerima_id = ?) AND p.status = 'diterima'
         )
       )
     ORDER BY i.created_at DESC
     LIMIT 80",
    "siiii",
    $batasWaktu, $userId, $userId, $userId, $userId
);

$cerita = array_map(fn($row) => dataInstan($row, $userId), $rows);

kirim([
    "success" => true,
    "cerita" => $cerita,
    "teman" => daftarTeman($userId),
    "permintaan" => daftarPermintaanMasuk($userId),
    "obrolan" => daftarObrolan($userId),
]);
