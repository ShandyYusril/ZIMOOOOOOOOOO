<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$q = trim((string) ($_GET["q"] ?? ""));
if ($q === "") {
    kirim(["success" => true, "data" => []]);
}
$aman = str_replace(["\\", "%", "_"], ["\\\\", "\\%", "\\_"], $q);
$like = "%" . $aman . "%";
$rows = ambilSemua(
    "SELECT id, nama, nama_karakter, email FROM users WHERE id <> ? AND (nama LIKE ? OR nama_karakter LIKE ? OR email LIKE ?) ORDER BY nama ASC LIMIT 20",
    "isss",
    $userId, $like, $like, $like
);
$data = [];
foreach ($rows as $row) {
    $u = dataRingkasUser($row);
    $u["status"] = statusPertemanan($userId, (int) $row["id"]);
    $data[] = $u;
}
kirim(["success" => true, "data" => $data]);
