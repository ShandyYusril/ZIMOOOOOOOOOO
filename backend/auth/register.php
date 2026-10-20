<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$input = ambilInput();
$nama = trim($input["nama"] ?? "");
$email = strtolower(trim($input["email"] ?? ""));
$password = $input["password"] ?? "";

if ($nama === "" || $email === "" || $password === "") {
    kirim(["success" => false, "message" => "Nama, email, dan password wajib diisi"], 400);
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    kirim(["success" => false, "message" => "Format email tidak valid"], 400);
}
if (strlen($password) < 3) {
    kirim(["success" => false, "message" => "Password minimal 3 karakter"], 400);
}
if (ambilSatu("SELECT id FROM users WHERE email = ?", "s", $email)) {
    kirim(["success" => false, "message" => "Email sudah terdaftar"], 409);
}

$hash = password_hash($password, PASSWORD_DEFAULT);
jalankan("INSERT INTO users (nama, email, password) VALUES (?, ?, ?)", "sss", $nama, $email, $hash);
$userId = mysqli_insert_id($koneksi);

kirim(["success" => true, "message" => "Registrasi berhasil", "token" => buatToken($userId), "user" => dataUser($userId)], 201);
