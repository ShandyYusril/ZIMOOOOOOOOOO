<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

kirim(["success" => true, "user" => dataUser(wajibLogin())]);
