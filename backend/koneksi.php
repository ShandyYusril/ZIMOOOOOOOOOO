<?php
date_default_timezone_set("Asia/Jakarta");

// Semua kredensial ada di backend/rahasia.php (tidak ikut git).
// Salin dari backend/rahasia.contoh.php lalu isi nilai aslinya.
$fileRahasia = __DIR__ . "/rahasia.php";
if (is_file($fileRahasia)) require_once $fileRahasia;

// Saat diakses dari laptop/HP di jaringan lokal, pakai MySQL XAMPP.
// Saat sudah di-upload ke hosting, otomatis pakai database hosting.
$namaHost = strtolower($_SERVER["HTTP_HOST"] ?? "");
$hostLokal = strpos($namaHost, "localhost") !== false
    || strpos($namaHost, "127.0.0.1") !== false
    || preg_match('/^(192\.168\.|10\.|172\.(1[6-9]|2[0-9]|3[01])\.)/', $namaHost) === 1;

if ($hostLokal) {
    $host = defined("DB_LOKAL_HOST") ? DB_LOKAL_HOST : "localhost";
    $user = defined("DB_LOKAL_USER") ? DB_LOKAL_USER : "root";
    $pass = defined("DB_LOKAL_PASS") ? DB_LOKAL_PASS : "";
    $database = defined("DB_LOKAL_NAME") ? DB_LOKAL_NAME : "zimo_flutter";
} else {
    $host = defined("DB_HOSTING_HOST") ? DB_HOSTING_HOST : "";
    $user = defined("DB_HOSTING_USER") ? DB_HOSTING_USER : "";
    $pass = defined("DB_HOSTING_PASS") ? DB_HOSTING_PASS : "";
    $database = defined("DB_HOSTING_NAME") ? DB_HOSTING_NAME : "";
}

$koneksi = mysqli_connect($host, $user, $pass, $database);
if (!$koneksi) {
    http_response_code(500);
    header("Content-Type: application/json; charset=utf-8");
    die(json_encode(["success" => false, "message" => "Koneksi gagal: " . mysqli_connect_error()]));
}
mysqli_set_charset($koneksi, "utf8mb4");
mysqli_query($koneksi, "SET time_zone = '+07:00'");
