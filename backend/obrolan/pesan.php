<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$input = ambilInput();
$temanId = (int) ($input["teman_id"] ?? 0);
if ($temanId <= 0 || !pastikanTeman($userId, $temanId)) {
    kirim(["success" => false, "message" => "Kamu harus berteman dulu untuk mengobrol"], 403);
}

jalankan("UPDATE pesan SET dibaca = 1 WHERE pengirim_id = ? AND penerima_id = ? AND dibaca = 0", "ii", $temanId, $userId);
$rows = ambilSemua(
    "SELECT id, pengirim_id, instan_id, isi, created_at FROM pesan WHERE (pengirim_id = ? AND penerima_id = ?) OR (pengirim_id = ? AND penerima_id = ?) ORDER BY id ASC LIMIT 300",
    "iiii",
    $userId, $temanId, $temanId, $userId
);
$pesan = array_map(fn($r) => [
    "id" => (int) $r["id"],
    "dariSaya" => ((int) $r["pengirim_id"] === (int) $userId),
    "instanId" => $r["instan_id"] !== null ? (int) $r["instan_id"] : null,
    "isi" => $r["isi"],
    "waktu" => isoWaktu($r["created_at"]),
], $rows);

kirim(["success" => true, "pesan" => $pesan]);
