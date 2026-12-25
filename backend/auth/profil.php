<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$userId = wajibLogin();
$input = ambilInput();

// Semua field opsional: yang tidak dikirim tetap memakai nilai lama
$user = ambilSatu("SELECT nama, email, password, nama_karakter FROM users WHERE id = ?", "i", $userId);
$nama = trim($input["nama"] ?? $user["nama"]);
$email = strtolower(trim($input["email"] ?? $user["email"]));
$namaKarakter = trim($input["nama_karakter"] ?? $user["nama_karakter"]);
$passwordLama = $input["password_lama"] ?? "";
$passwordBaru = $input["password_baru"] ?? "";

if ($nama === "") {
    kirim(["success" => false, "message" => "Nama wajib diisi"], 400);
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    kirim(["success" => false, "message" => "Format email tidak valid"], 400);
}
if (mb_strlen($namaKarakter) > 20 || ($namaKarakter === "" && $user["nama_karakter"] !== "")) {
    kirim(["success" => false, "message" => "Nama karakter wajib diisi (maks 20 huruf)"], 400);
}
if (ambilSatu("SELECT id FROM users WHERE email = ? AND id <> ?", "si", $email, $userId)) {
    kirim(["success" => false, "message" => "Email sudah dipakai akun lain"], 409);
}

// Password hanya diganti kalau password baru diisi. Akun Google (tanpa password) boleh membuat password tanpa password lama
$hash = $user["password"];
if ($passwordBaru !== "") {
    if ($hash !== null && !password_verify($passwordLama, $hash)) {
        kirim(["success" => false, "message" => "Password lama salah"], 400);
    }
    if (strlen($passwordBaru) < 8) {
        kirim(["success" => false, "message" => "Password baru minimal 8 karakter"], 400);
    }
    $hash = password_hash($passwordBaru, PASSWORD_DEFAULT);
}

jalankan("UPDATE users SET nama = ?, email = ?, nama_karakter = ?, password = ? WHERE id = ?", "ssssi", $nama, $email, $namaKarakter, $hash, $userId);

kirim(["success" => true, "message" => "Profil diperbarui", "user" => dataUser($userId)]);
