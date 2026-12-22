<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$input = ambilInput();
$temanId = (int) ($input["teman_id"] ?? 0);
$isi = trim((string) ($input["isi"] ?? ""));
$instanId = isset($input["instan_id"]) ? (int) $input["instan_id"] : null;

if ($temanId <= 0 || !pastikanTeman($userId, $temanId)) {
    kirim(["success" => false, "message" => "Kamu harus berteman dulu untuk mengobrol"], 403);
}
if ($isi === "") {
    kirim(["success" => false, "message" => "Pesan tidak boleh kosong"], 400);
}
if (mb_strlen($isi) > 500) {
    $isi = mb_substr($isi, 0, 500);
}
if ($instanId !== null && $instanId > 0) {
    if (!instanBolehDilihat($instanId, $userId)) $instanId = null;
} else {
    $instanId = null;
}

if ($instanId !== null) {
    jalankan(
        "INSERT INTO pesan (pengirim_id, penerima_id, instan_id, isi, dibaca) VALUES (?, ?, ?, ?, 0)",
        "iiis",
        $userId, $temanId, $instanId, $isi
    );
} else {
    jalankan(
        "INSERT INTO pesan (pengirim_id, penerima_id, isi, dibaca) VALUES (?, ?, ?, 0)",
        "iis",
        $userId, $temanId, $isi
    );
}
$id = mysqli_insert_id($koneksi);
$row = ambilSatu("SELECT id, pengirim_id, instan_id, isi, created_at FROM pesan WHERE id = ?", "i", $id);
kirim([
    "success" => true,
    "pesan" => [
        "id" => (int) $row["id"],
        "dariSaya" => true,
        "instanId" => $row["instan_id"] !== null ? (int) $row["instan_id"] : null,
        "isi" => $row["isi"],
        "waktu" => isoWaktu($row["created_at"]),
    ],
], 201);
