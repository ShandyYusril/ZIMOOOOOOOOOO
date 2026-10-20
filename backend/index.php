<?php
include "helpers/response.php";
include "koneksi.php";

kirim([
    "success" => true,
    "app_version" => "1.0.0",
    "message" => "API ZIMO Berhasil Terhubung",
]);
