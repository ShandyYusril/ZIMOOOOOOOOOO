<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/sosial.php";

$userId = wajibLogin();
$input = ambilInput();

$base64 = (string) ($input["foto"] ?? "");
if (strpos($base64, ",") !== false && stripos($base64, "base64") !== false) {
    $base64 = substr($base64, strpos($base64, ",") + 1);
}
$base64 = preg_replace("/\s+/", "", $base64);
if ($base64 === "" || strlen($base64) > 4000000) {
    kirim(["success" => false, "message" => "Foto tidak valid atau terlalu besar"], 400);
}

$dataFoto = base64_decode($base64, true);
if ($dataFoto === false || strlen($dataFoto) < 100 || strlen($dataFoto) > 3000000) {
    kirim(["success" => false, "message" => "Foto tidak valid atau terlalu besar"], 400);
}
$info = @getimagesizefromstring($dataFoto);
$mime = $info["mime"] ?? "";
$ext = ["image/jpeg" => "jpg", "image/jpg" => "jpg", "image/png" => "png", "image/webp" => "webp"][$mime] ?? null;
if ($ext === null) {
    kirim(["success" => false, "message" => "Foto harus berupa gambar JPG, PNG, atau WEBP"], 400);
}

$caption = trim((string) ($input["caption"] ?? ""));
if (mb_strlen($caption) > 180) {
    $caption = mb_substr($caption, 0, 180);
}

$itemsMentah = $input["items"] ?? [];
if (!is_array($itemsMentah)) $itemsMentah = [];
$items = [];
foreach (array_slice($itemsMentah, 0, 8) as $it) {
    $nama = trim((string) ($it["nama"] ?? ""));
    $gram = (int) ($it["gram"] ?? 0);
    if ($nama !== "" && $gram > 0) {
        $items[] = ["nama" => mb_substr($nama, 0, 80), "gram" => min($gram, 3000)];
    }
}
if (count($items) === 0) {
    kirim(["success" => false, "message" => "Instan hanya bisa berisi makanan atau minuman"], 400);
}

[$hitung, $total] = hitungItemInstan($items);
if (count($hitung) === 0) {
    kirim(["success" => false, "message" => "Makanan atau minuman tidak dikenali"], 400);
}

if ($caption === "") {
    $caption = $hitung[0]["nama"];
}

if (ZIMO_DB_DRIVER === "pgsql") {
    $fotoRel = "";
} else {
    $dir = __DIR__ . "/../uploads/instan";
    if (!is_dir($dir)) {
        @mkdir($dir, 0775, true);
    }
    if (!is_dir($dir) || !is_writable($dir)) {
        kirim(["success" => false, "message" => "Folder upload tidak bisa ditulis"], 500);
    }
    $namaFile = "instan_" . $userId . "_" . time() . "_" . bin2hex(random_bytes(4)) . "." . $ext;
    $pathFile = $dir . "/" . $namaFile;
    if (@file_put_contents($pathFile, $dataFoto) === false) {
        kirim(["success" => false, "message" => "Gagal menyimpan foto"], 500);
    }
    $fotoRel = "uploads/instan/" . $namaFile;
}

$kalori = (int) round($total["kalori"]);
jalankan(
    "INSERT INTO instan (user_id, foto, caption, kalori, protein, lemak, karbo) VALUES (?, ?, ?, ?, ?, ?, ?)",
    "issiddd",
    $userId, $fotoRel, $caption, $kalori,
    round($total["protein"], 1), round($total["lemak"], 1), round($total["karbo"], 1)
);
$instanId = idTerakhir();
if (ZIMO_DB_DRIVER === "pgsql") {
    $fotoRel = "instan/foto.php?id=" . $instanId;
    jalankan("UPDATE instan SET foto = ? WHERE id = ?", "si", $fotoRel, $instanId);
    jalankan("INSERT INTO instan_foto (instan_id, data, mime) VALUES (?, ?, ?)", "iss", $instanId, $base64, $mime);
}
foreach ($hitung as $h) {
    jalankan("INSERT INTO instan_item (instan_id, nama, gram, kalori) VALUES (?, ?, ?, ?)", "isii", $instanId, $h["nama"], $h["gram"], $h["kalori"]);
}

$row = ambilSatu("SELECT * FROM instan WHERE id = ?", "i", $instanId);
kirim(["success" => true, "instan" => dataInstan($row, $userId)], 201);
