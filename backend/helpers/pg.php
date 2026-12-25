<?php
// Mengubah alamat postgresql://user:pass@host:port/db menjadi [dsn, user, pass, port] untuk PDO.
// Dipakai koneksi.php dan db_sql/pindah.php. Bisa untuk Neon maupun Supabase.
function bagianPostgres($url)
{
    $bagian = parse_url($url);
    if (!$bagian || empty($bagian["host"]) || empty($bagian["user"])) {
        throw new RuntimeException("Alamat database tidak valid");
    }
    $host = $bagian["host"];
    $port = (int) ($bagian["port"] ?? 5432);
    $database = ltrim($bagian["path"] ?? "", "/") ?: "postgres";
    parse_str($bagian["query"] ?? "", $query);
    $sslmode = $query["sslmode"] ?? "require";

    $dsn = "pgsql:host=$host;port=$port;dbname=$database;sslmode=$sslmode";
    // Hanya Neon yang butuh nama endpoint, server lain menolak opsi ini
    if (substr($host, -10) === ".neon.tech") {
        $dsn .= ";options=endpoint=" . preg_replace('/-pooler$/', '', explode(".", $host)[0]);
    }
    return [$dsn, urldecode($bagian["user"]), urldecode($bagian["pass"] ?? ""), $port];
}
