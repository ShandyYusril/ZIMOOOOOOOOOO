<?php
$rute = (string) ($_GET["_rute"] ?? "");
$rute = trim(str_replace("\\", "/", $rute), "/");
unset($_GET["_rute"]);

if ($rute === "") {
    $rute = "index.php";
}

if (strpos($rute, "api/") === 0 || strpos($rute, "rahasia") === 0 || substr($rute, -4) !== ".php") {
    http_response_code(404);
    header("Content-Type: application/json; charset=utf-8");
    echo json_encode(["success" => false, "message" => "Endpoint tidak ditemukan"]);
    exit;
}

$root = realpath(__DIR__ . "/..");
$target = realpath($root . "/" . $rute);
if ($target === false || strpos($target, $root . DIRECTORY_SEPARATOR) !== 0 || !is_file($target)) {
    http_response_code(404);
    header("Content-Type: application/json; charset=utf-8");
    echo json_encode(["success" => false, "message" => "Endpoint tidak ditemukan"]);
    exit;
}

chdir(dirname($target));
require $target;
