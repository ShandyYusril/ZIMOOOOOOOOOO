<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$userId = wajibLogin();
$itemId = (int) (ambilInput()["item_id"] ?? 0);

$item = ambilSatu("SELECT harga FROM item WHERE id = ?", "i", $itemId);
if (!$item) {
    kirim(["success" => false, "message" => "Item tidak ditemukan"], 404);
}
if (ambilSatu("SELECT id FROM item_user WHERE user_id = ? AND item_id = ?", "ii", $userId, $itemId)) {
    kirim(["success" => false, "message" => "Item sudah dimiliki"], 409);
}

// Potong koin hanya kalau cukup (dicek di query supaya aman dari klik ganda)
$stmt = jalankan("UPDATE users SET koin = koin - ? WHERE id = ? AND koin >= ?", "iii", $item["harga"], $userId, $item["harga"]);
if (mysqli_stmt_affected_rows($stmt) === 0) {
    kirim(["success" => false, "message" => "Koin tidak cukup"], 400);
}
jalankan("INSERT INTO item_user (user_id, item_id) VALUES (?, ?)", "ii", $userId, $itemId);

kirim(["success" => true, "message" => "Berhasil dibeli", "user" => dataUser($userId)], 201);
