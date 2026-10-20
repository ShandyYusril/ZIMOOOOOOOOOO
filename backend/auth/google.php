<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

// Web Client ID dari Google Cloud Console (sama dengan googleClientId di app_config.dart)
const GOOGLE_CLIENT_ID = "474607458985-lu1pjm32e0fnm3tgce25voe53gs8t5vb.apps.googleusercontent.com";

$input = ambilInput();
$idToken = $input["id_token"] ?? "";
if ($idToken === "") {
    kirim(["success" => false, "message" => "Token Google wajib diisi"], 400);
}

// Google yang memverifikasi tanda tangan id_token, kita cek audience & email-nya
$respon = @file_get_contents("https://oauth2.googleapis.com/tokeninfo?id_token=" . urlencode($idToken));
$google = $respon ? json_decode($respon, true) : null;
if (!$google || ($google["aud"] ?? "") !== GOOGLE_CLIENT_ID || ($google["email_verified"] ?? "") !== "true") {
    kirim(["success" => false, "message" => "Login Google gagal, coba lagi"], 401);
}

$googleId = $google["sub"];
$email = strtolower($google["email"]);
$nama = trim($google["name"] ?? "") ?: explode("@", $email)[0];

$user = ambilSatu("SELECT id FROM users WHERE google_id = ?", "s", $googleId);
if (!$user) {
    // Email sudah terdaftar manual = hubungkan ke akun itu, kalau belum = buat akun baru
    $user = ambilSatu("SELECT id FROM users WHERE email = ?", "s", $email);
    if ($user) {
        jalankan("UPDATE users SET google_id = ? WHERE id = ?", "si", $googleId, $user["id"]);
    } else {
        jalankan("INSERT INTO users (nama, email, google_id) VALUES (?, ?, ?)", "sss", $nama, $email, $googleId);
        $user = ["id" => mysqli_insert_id($koneksi)];
    }
}

kirim(["success" => true, "message" => "Login berhasil", "token" => buatToken($user["id"]), "user" => dataUser($user["id"])]);
