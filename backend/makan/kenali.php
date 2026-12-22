<?php
include "../helpers/response.php";
include "../helpers/jwt.php";
include "../koneksi.php";
include "../helpers/db.php";
include "../helpers/deepseek.php";

wajibLogin();
$input = ambilInput();
$gambar = $input["gambar"] ?? "";
if ($gambar === "" || strlen($gambar) > 1500000) {
    kirim(["success" => false, "message" => "Foto tidak valid atau terlalu besar"], 400);
}

// Daftar nama dari database dikirim supaya AI memakai nama yang sama (gizi dihitung dari tabel, bukan dari AI = hemat token)
$daftar = implode(",", array_column(ambilSemua("SELECT nama_id FROM makanan"), "nama_id"));
$jawaban = tanyaGambar(
    "Foto makanan. Tulis tiap bahan/lauk yang terlihat + perkiraan berat (gram), nama dalam Bahasa Indonesia, pakai nama ini bila mirip: $daftar. " .
    'Balas JSON: {"items":[{"nama":"","gram":0}]}, maks 8 item, bukan makanan = items kosong.',
    $gambar
);
$balasan = $jawaban["content"];
// Antisipasi balasan dibungkus ```json ... ```
$hasil = $balasan && preg_match("/\{.*\}/s", $balasan, $m) ? json_decode($m[0], true) : null;
if (!is_array($hasil) || !isset($hasil["items"])) {
    $pesan = $jawaban["error"] ?? "AI belum bisa membaca foto, coba lagi atau isi manual";
    kirim(["success" => false, "message" => $pesan], 502);
}

$items = [];
foreach (array_slice($hasil["items"], 0, 8) as $item) {
    $nama = trim($item["nama"] ?? "");
    $gram = (int) ($item["gram"] ?? 0);
    if ($nama !== "" && $gram > 0) {
        $items[] = ["nama" => mb_substr($nama, 0, 80), "gram" => min($gram, 2000)];
    }
}
kirim(["success" => true, "items" => $items]);
