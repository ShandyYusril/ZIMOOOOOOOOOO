<?php
// Helper fitur sosial: pertemanan, instan (story makanan), dan obrolan.

function isoWaktu($mysqlDate)
{
    if (!$mysqlDate) return null;
    return date("c", strtotime($mysqlDate));
}

function dataRingkasUser($row)
{
    return [
        "id" => (int) $row["id"],
        "nama" => $row["nama"] ?? "",
        "namaKarakter" => $row["nama_karakter"] ?? "",
        "email" => $row["email"] ?? "",
    ];
}

function statusPertemanan($a, $b)
{
    $a = (int) $a;
    $b = (int) $b;
    if ($a === $b) return "saya";
    $row = ambilSatu(
        "SELECT pengirim_id, penerima_id, status FROM pertemanan WHERE (pengirim_id = ? AND penerima_id = ?) OR (pengirim_id = ? AND penerima_id = ?) LIMIT 1",
        "iiii",
        $a, $b, $b, $a
    );
    if (!$row) return "none";
    if ($row["status"] === "diterima") return "teman";
    return ((int) $row["pengirim_id"] === $a) ? "menunggu" : "masuk";
}

function pastikanTeman($a, $b)
{
    return statusPertemanan($a, $b) === "teman";
}

function daftarTeman($userId)
{
    $rows = ambilSemua(
        "SELECT u.id, u.nama, u.nama_karakter, u.email FROM pertemanan p JOIN users u ON u.id = CASE WHEN p.pengirim_id = ? THEN p.penerima_id ELSE p.pengirim_id END WHERE (p.pengirim_id = ? OR p.penerima_id = ?) AND p.status = 'diterima' ORDER BY u.nama ASC",
        "iii",
        $userId, $userId, $userId
    );
    return array_map("dataRingkasUser", $rows);
}

function daftarPermintaanMasuk($userId)
{
    $rows = ambilSemua(
        "SELECT u.id, u.nama, u.nama_karakter, u.email FROM pertemanan p JOIN users u ON u.id = p.pengirim_id WHERE p.penerima_id = ? AND p.status = 'menunggu' ORDER BY p.created_at DESC",
        "i",
        $userId
    );
    return array_map("dataRingkasUser", $rows);
}

// Hitung gizi item (nama, gram) dari katalog makanan. Nama tak dikenal memakai perkiraan 120 kkal/100 gr.
function hitungItemInstan($items)
{
    $total = ["kalori" => 0, "protein" => 0, "lemak" => 0, "karbo" => 0];
    $hitung = [];
    foreach ($items as $item) {
        $nama = trim((string) ($item["nama"] ?? ""));
        $gram = (int) ($item["gram"] ?? 0);
        if ($nama === "" || $gram < 1) continue;
        $gram = min($gram, 3000);
        $m = ambilSatu(
            "SELECT kategori, kalori, protein, lemak, karbo FROM makanan WHERE LOWER(nama_id) = LOWER(?) OR LOWER(nama_en) = LOWER(?) LIMIT 1",
            "ss",
            $nama, $nama
        ) ?? ["kategori" => "", "kalori" => 120, "protein" => 4, "lemak" => 4, "karbo" => 16];
        $f = $gram / 100;
        foreach ($total as $k => $_) {
            $total[$k] += $m[$k] * $f;
        }
        $hitung[] = [
            "nama" => $nama,
            "gram" => $gram,
            "kalori" => (int) round($m["kalori"] * $f),
        ];
    }
    return [$hitung, $total];
}

// Tautan foto bertanda tangan: <Image> tidak bisa mengirim token login, jadi izinnya ada di URL.
// Hanya diberikan lewat dataInstan (pemilik/teman). Kedaluwarsa dibulatkan per hari supaya cache tetap terpakai.
function tandaFoto($instanId, $exp)
{
    return hash_hmac("sha256", "foto:" . (int) $instanId . ":" . (int) $exp, rahasiaJwt());
}

function urlFotoInstan($foto, $instanId)
{
    if (strpos((string) $foto, "instan/foto.php") !== 0) return $foto;
    $exp = (intdiv(time(), 86400) + 2) * 86400;
    return "instan/foto.php?id=" . (int) $instanId . "&exp=" . $exp . "&t=" . tandaFoto($instanId, $exp);
}

function dataInstan($row, $userId)
{
    $author = ambilSatu("SELECT id, nama, nama_karakter FROM users WHERE id = ?", "i", (int) $row["user_id"]);
    $items = ambilSemua("SELECT nama, gram, kalori FROM instan_item WHERE instan_id = ? ORDER BY id ASC", "i", (int) $row["id"]);
    $suka = ambilSatu(
        "SELECT COUNT(*) AS n, SUM(CASE WHEN user_id = ? THEN 1 ELSE 0 END) AS saya FROM instan_suka WHERE instan_id = ?",
        "ii",
        $userId, (int) $row["id"]
    );
    $dilihat = ambilSatu("SELECT COUNT(*) AS n FROM instan_dilihat WHERE instan_id = ?", "i", (int) $row["id"]);
    return [
        "id" => (int) $row["id"],
        "penulis" => [
            "id" => (int) ($author["id"] ?? $row["user_id"]),
            "nama" => $author["nama"] ?? "",
            "namaKarakter" => $author["nama_karakter"] ?? "",
        ],
        "saya" => ((int) $row["user_id"] === (int) $userId),
        "foto" => urlFotoInstan($row["foto"], $row["id"]),
        "caption" => $row["caption"] ?? "",
        "gizi" => [
            "kalori" => (int) $row["kalori"],
            "protein" => (float) $row["protein"],
            "lemak" => (float) $row["lemak"],
            "karbo" => (float) $row["karbo"],
        ],
        "items" => array_map(fn($it) => [
            "nama" => $it["nama"],
            "gram" => (int) $it["gram"],
            "kalori" => (int) $it["kalori"],
        ], $items),
        "dibuat" => isoWaktu($row["created_at"]),
        "suka" => ((int) ($suka["saya"] ?? 0) > 0),
        "jumlahSuka" => (int) ($suka["n"] ?? 0),
        "dilihat" => (int) ($dilihat["n"] ?? 0),
    ];
}

function instanBolehDilihat($instanId, $userId)
{
    $row = ambilSatu("SELECT id, user_id FROM instan WHERE id = ?", "i", (int) $instanId);
    if (!$row) return null;
    if ((int) $row["user_id"] === (int) $userId) return $row;
    if (pastikanTeman($userId, (int) $row["user_id"])) return $row;
    return null;
}

function daftarObrolan($userId)
{
    $hasil = [];
    foreach (daftarTeman($userId) as $teman) {
        $tid = (int) $teman["id"];
        $akhir = ambilSatu(
            "SELECT isi, created_at FROM pesan WHERE (pengirim_id = ? AND penerima_id = ?) OR (pengirim_id = ? AND penerima_id = ?) ORDER BY id DESC LIMIT 1",
            "iiii",
            $userId, $tid, $tid, $userId
        );
        $belum = ambilSatu(
            "SELECT COUNT(*) AS n FROM pesan WHERE pengirim_id = ? AND penerima_id = ? AND dibaca = 0",
            "ii",
            $tid, $userId
        );
        $hasil[] = [
            "teman" => $teman,
            "pesanTerakhir" => $akhir["isi"] ?? "",
            "waktu" => $akhir ? isoWaktu($akhir["created_at"]) : null,
            "belumDibaca" => (int) ($belum["n"] ?? 0),
        ];
    }
    usort($hasil, function ($a, $b) {
        $wa = $a["waktu"] ? strtotime($a["waktu"]) : 0;
        $wb = $b["waktu"] ? strtotime($b["waktu"]) : 0;
        if ($wa === $wb) return strcasecmp($a["teman"]["nama"], $b["teman"]["nama"]);
        return $wb <=> $wa;
    });
    return $hasil;
}
