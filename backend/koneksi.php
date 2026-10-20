<?php
date_default_timezone_set("Asia/Jakarta");
// $host = "localhost";
// $user = "root";
// $pass = "";
// $database = "zimo_flutter";

$host = "avellino-db.id.domainesia.com:3306";
$user = "GANTI_DI_RAHASIA_PHP";
$pass = "GANTI_DI_RAHASIA_PHP";
$database = "GANTI_DI_RAHASIA_PHP";

$koneksi = mysqli_connect($host, $user, $pass, $database);
if (!$koneksi) {
    http_response_code(500);
    header("Content-Type: application/json; charset=utf-8");
    die(json_encode(["success" => false, "message" => "Koneksi gagal: " . mysqli_connect_error()]));
}
mysqli_set_charset($koneksi, "utf8mb4");
mysqli_query($koneksi, "SET time_zone = '+07:00'");
