<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/streak.php";

$userId = wajibLogin();
kirim(["success" => true, "streak" => dataStreak($userId)]);
