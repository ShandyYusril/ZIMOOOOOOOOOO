<?php
date_default_timezone_set("Asia/Jakarta");

// Semua kredensial ada di backend/rahasia.php (tidak ikut git).
// Di Vercel, kredensial diisi lewat Environment Variables.
$fileRahasia = __DIR__ . "/rahasia.php";
if (is_file($fileRahasia)) require_once $fileRahasia;

$urlDatabase = getenv("DATABASE_URL") ?: getenv("POSTGRES_URL") ?: "";

if ($urlDatabase !== "") {
    $bagian = parse_url($urlDatabase);
    $hostDb = $bagian["host"] ?? "";
    $portDb = $bagian["port"] ?? 5432;
    $user = urldecode($bagian["user"] ?? "");
    $pass = urldecode($bagian["pass"] ?? "");
    $database = ltrim($bagian["path"] ?? "", "/");
    parse_str($bagian["query"] ?? "", $query);
    $sslmode = $query["sslmode"] ?? "require";
    $endpointId = preg_replace('/-pooler$/', '', explode(".", $hostDb)[0]);
    $dsn = "pgsql:host=$hostDb;port=$portDb;dbname=$database;sslmode=$sslmode;options=endpoint=$endpointId";
    $driverDb = "pgsql";
} else {
    // Saat diakses dari laptop/HP di jaringan lokal, pakai MySQL XAMPP.
    // Saat di hosting, otomatis pakai database hosting.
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

    $hostOnly = $host;
    $portDb = 3306;
    if (strpos($host, ":") !== false) {
        [$hostOnly, $portDb] = explode(":", $host, 2);
    }
    $dsn = "mysql:host=$hostOnly;port=$portDb;dbname=$database;charset=utf8mb4";
    $driverDb = "mysql";
}

define("ZIMO_DB_DRIVER", $driverDb);

try {
    $koneksi = new PDO($dsn, $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
    if ($driverDb === "mysql") {
        $koneksi->exec("SET time_zone = '+07:00'");
    } else {
        $koneksi->exec("SET TIME ZONE 'Asia/Jakarta'");
    }
} catch (Throwable $e) {
    http_response_code(500);
    header("Content-Type: application/json; charset=utf-8");
    die(json_encode(["success" => false, "message" => "Koneksi gagal: " . $e->getMessage()]));
}
