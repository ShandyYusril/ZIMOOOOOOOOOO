<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$userId = wajibLogin();
$input = ambilInput();
$itemId = (int) ($input["item_id"] ?? 0);
$pakai = !empty($input["pakai"]) ? 1 : 0;

$item = ambilSatu("SELECT i.jenis, i.posisi FROM item_user u JOIN item i ON i.id = u.item_id WHERE u.user_id = ? AND u.item_id = ?", "ii", $userId, $itemId);
if (!$item) {
    kirim(["success" => false, "message" => "Beli item ini dulu"], 400);
}

// Latar: hanya satu. Baju: hanya satu per posisi (kepala/wajah/badan/tangan/kaki)
if ($pakai) {
    jalankan(
        "UPDATE item_user SET dipakai = 0
         WHERE user_id = ? AND item_id IN (SELECT id FROM item WHERE jenis = ? AND (jenis = 'latar' OR posisi = ?))",
        "iss",
        $userId, $item["jenis"], $item["posisi"]
    );
}
jalankan("UPDATE item_user SET dipakai = ? WHERE user_id = ? AND item_id = ?", "iii", $pakai, $userId, $itemId);

kirim(["success" => true, "message" => $pakai ? "Item dipakai" : "Item dilepas"]);
