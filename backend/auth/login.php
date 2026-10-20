<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$input = ambilInput();
$email = strtolower(trim($input["email"] ?? ""));
$password = $input["password"] ?? "";

if ($email === "" || $password === "") {
    kirim(["success" => false, "message" => "Email dan password wajib diisi"], 400);
}

$user = ambilSatu("SELECT id, password FROM users WHERE email = ?", "s", $email);

// Akun Google tidak punya password, jadi tidak bisa login lewat form ini
if (!$user || !$user["password"] || !password_verify($password, $user["password"])) {
    kirim(["success" => false, "message" => "Email atau password salah"], 401);
}

kirim(["success" => true, "message" => "Login berhasil", "token" => buatToken($user["id"]), "user" => dataUser($user["id"])]);
