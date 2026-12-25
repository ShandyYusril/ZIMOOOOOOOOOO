<?php
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/jwt.php";
include "../helpers/sosial.php";

$id = (int) ($_GET["id"] ?? 0);
if ($id <= 0) {
    http_response_code(404);
    exit;
}
$exp = (int) ($_GET["exp"] ?? 0);
if ($exp < time() || !hash_equals(tandaFoto($id, $exp), (string) ($_GET["t"] ?? ""))) {
    http_response_code(403);
    exit;
}
$row = ambilSatu("SELECT data, mime FROM instan_foto WHERE instan_id = ?", "i", $id);
if (!$row || ($row["data"] ?? "") === "") {
    http_response_code(404);
    exit;
}
$data = base64_decode($row["data"], true);
if ($data === false) {
    http_response_code(404);
    exit;
}
header("Content-Type: " . ($row["mime"] ?: "image/jpeg"));
header("Cache-Control: private, max-age=86400");
echo $data;
