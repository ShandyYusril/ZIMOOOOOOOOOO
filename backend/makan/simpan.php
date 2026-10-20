<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";

$userId = wajibLogin();
$input = ambilInput();
$jenis = $input["jenis"] ?? "";
$menu = trim($input["menu"] ?? "");
$items = $input["items"] ?? [];

if (!in_array($jenis, ["sarapan", "berat", "camilan"]) || !is_array($items) || count($items) === 0) {
    kirim(["success" => false, "message" => "Isi minimal satu makanan"], 400);
}

// Hitung gizi tiap item dari tabel makanan (per 100 gr). Nama yang tidak dikenal diperkirakan 120 kkal/100 gr
$total = ["kalori" => 0, "protein" => 0, "lemak" => 0, "karbo" => 0];
$hitung = [];
foreach ($items as $item) {
    $nama = trim($item["nama"] ?? "");
    $gram = (int) ($item["gram"] ?? 0);
    if ($nama === "" || $gram < 1 || $gram > 5000) {
        continue;
    }
    $m = ambilSatu("SELECT kategori, kalori, protein, lemak, karbo FROM makanan WHERE LOWER(nama_id) = LOWER(?) OR LOWER(nama_en) = LOWER(?) LIMIT 1", "ss", $nama, $nama)
        ?? ["kategori" => "", "kalori" => 120, "protein" => 4, "lemak" => 4, "karbo" => 16];
    $f = $gram / 100;
    foreach ($total as $k => $_) {
        $total[$k] += $m[$k] * $f;
    }
    $hitung[] = [$nama, $m["kategori"], $gram, (int) round($m["kalori"] * $f)];
}
if (count($hitung) === 0) {
    kirim(["success" => false, "message" => "Nama dan berat makanan tidak valid"], 400);
}

if ($menu === "") {
    $menu = $hitung[0][0];
}
$kalori = (int) round($total["kalori"]);
jalankan(
    "INSERT INTO makan (user_id, jenis, menu, kalori, protein, lemak, karbo) VALUES (?, ?, ?, ?, ?, ?, ?)",
    "issiddd",
    $userId, $jenis, mb_substr($menu, 0, 100), $kalori, round($total["protein"], 1), round($total["lemak"], 1), round($total["karbo"], 1)
);
$makanId = mysqli_insert_id($koneksi);
foreach ($hitung as [$nama, $kategori, $gram, $kal]) {
    jalankan("INSERT INTO makan_item (makan_id, nama, kategori, gram, kalori) VALUES (?, ?, ?, ?, ?)", "issii", $makanId, $nama, $kategori, $gram, $kal);
}

// Peringatan alergi: nama makanan mengandung kata dari survei terakhir
$peringatan = [];
$survei = ambilSatu("SELECT alergi FROM survei WHERE user_id = ? ORDER BY id DESC LIMIT 1", "i", $userId);
foreach (preg_split("/[,;\n]+/", $survei["alergi"] ?? "") as $a) {
    $a = trim($a);
    if ($a === "" || in_array(mb_strtolower($a), ["tidak", "tidak ada", "no", "none", "-"])) {
        continue;
    }
    foreach ($hitung as $h) {
        if (mb_stripos($h[0], $a) !== false || mb_stripos($menu, $a) !== false) {
            $peringatan[] = $a;
            break;
        }
    }
}

// Koin hanya untuk 3 catatan makan pertama tiap hari
$hariIni = ambilSatu("SELECT COUNT(*) AS n FROM makan WHERE user_id = ? AND DATE(created_at) = CURDATE()", "i", $userId)["n"];
$koin = $hariIni <= 3 ? 500 : 0;
if ($koin > 0) {
    tambahKoin($userId, $koin);
}

kirim([
    "success" => true,
    "message" => "Makanan tercatat",
    "koin_didapat" => $koin,
    "peringatan_alergi" => $peringatan,
    "kalori" => $kalori,
    "protein" => round($total["protein"], 1),
    "lemak" => round($total["lemak"], 1),
    "karbo" => round($total["karbo"], 1),
    "items" => array_map(fn($h) => ["nama" => $h[0], "gram" => $h[2], "kalori" => $h[3]], $hitung),
    "user" => dataUser($userId),
], 201);
