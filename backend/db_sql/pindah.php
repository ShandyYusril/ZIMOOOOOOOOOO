<?php
// Memindahkan semua data Zimo v1 dari database lama (Neon) ke Supabase, lalu mencocokkan hasilnya.
// Database lama hanya dibaca. Di Supabase hanya schema milik v1 yang disentuh, tabel v2 tidak.
//
//   php -d extension=pdo_pgsql db_sql/pindah.php cek       lihat kondisi kedua database saja
//   php -d extension=pdo_pgsql db_sql/pindah.php salin     salin data (tujuan harus masih kosong)
//   php -d extension=pdo_pgsql db_sql/pindah.php ulang     kosongkan salinan lama, lalu salin lagi
//   php -d extension=pdo_pgsql db_sql/pindah.php cadangkan <file.sql.gz>
//
// Alamat dibaca dari backend/.env.local (DATABASE_URL_UNPOOLED) dan backend/.env.supabase (SUPABASE_DB_URL).
if (PHP_SAPI !== "cli") exit;
require __DIR__ . "/../helpers/pg.php";
ini_set("memory_limit", "1G");

const TABEL = [
    "users", "catatan_harian", "informasi", "item", "item_user", "makan", "makanan", "makan_item", "olahraga",
    "olahraga_log", "quest", "quest_klaim", "survei", "pertemanan", "instan", "instan_item", "instan_suka",
    "instan_dilihat", "pesan", "instan_foto", "login_gagal",
];
// Dibuat otomatis oleh server saat dibutuhkan, jadi boleh belum ada di database lama
const TABEL_BOLEH_HILANG = ["login_gagal"];

function berhenti($pesan)
{
    fwrite(STDERR, "BERHENTI: $pesan\n");
    exit(1);
}

function alamat($nama, $file)
{
    if (getenv($nama)) return getenv($nama);
    $isi = @file_get_contents(__DIR__ . "/../$file");
    if ($isi === false) berhenti("file backend/$file belum ada");
    if (!preg_match('/^\s*' . $nama . '\s*=\s*["\']?([^"\'\r\n]+)/m', $isi, $cocok)) berhenti("$nama belum diisi di backend/$file");
    return trim($cocok[1]);
}

function sambung($url)
{
    [$dsn, $user, $pass] = bagianPostgres($url);
    return new PDO($dsn, $user, $pass, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]);
}

function kunci($tabel)
{
    return $tabel === "instan_foto" ? "instan_id" : "id";
}

// Nama kolom per tabel di schema yang sedang aktif
function kolomTabel($db)
{
    $hasil = [];
    $sql = "SELECT table_name, column_name FROM information_schema.columns WHERE table_schema = current_schema() ORDER BY table_name, ordinal_position";
    foreach ($db->query($sql) as $k) $hasil[$k["table_name"]][] = $k["column_name"];
    return $hasil;
}

// Jumlah baris, kunci terbesar, dan sidik jari seluruh isi tabel
function ringkas($db, $tabel, $kolom)
{
    $kunci = kunci($tabel);
    $daftar = implode(", ", $kolom);
    return $db->query("SELECT COUNT(*) AS jumlah, COALESCE(MAX($kunci), 0) AS maks, COALESCE(md5(string_agg(md5(ROW($daftar)::text), '' ORDER BY $kunci)), '-') AS sidik FROM $tabel")->fetch();
}

// Baris diambil bertahap supaya foto tidak memenuhi memori
function potongan($db, $tabel, $kolom)
{
    $kunci = kunci($tabel);
    $isi = $tabel === "instan_foto" ? 5 : 500;
    $terakhir = null;
    do {
        $syarat = $terakhir === null ? "" : "WHERE $kunci > " . (int) $terakhir;
        $baris = $db->query("SELECT " . implode(", ", $kolom) . " FROM $tabel $syarat ORDER BY $kunci LIMIT $isi")->fetchAll();
        if ($baris) {
            $terakhir = end($baris)[$kunci];
            yield $baris;
        }
    } while (count($baris) === $isi);
}

function posisiUrutan($db, $tabel)
{
    if ($tabel === "instan_foto") return null;
    $nama = $db->query("SELECT pg_get_serial_sequence('$tabel', 'id')")->fetchColumn();
    return $nama ? $db->query("SELECT last_value, is_called FROM $nama")->fetch() : null;
}

$mode = $argv[1] ?? "";
if (!in_array($mode, ["cek", "salin", "ulang", "cadangkan"], true)) berhenti("pilih: cek, salin, ulang, atau cadangkan");

try {
    $lama = sambung(alamat("DATABASE_URL_UNPOOLED", ".env.local"));
    $lama->exec("BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY");
    $lama->exec("SET LOCAL TIME ZONE 'UTC'");
    $kolomLama = kolomTabel($lama);
    foreach (array_diff(array_keys($kolomLama), TABEL) as $asing) echo "PERINGATAN: tabel $asing di database lama tidak dikenal dan tidak disalin\n";
    foreach (array_diff(TABEL, array_keys($kolomLama), TABEL_BOLEH_HILANG) as $hilang) berhenti("tabel $hilang tidak ada di database lama");
    $tabelSalin = array_values(array_intersect(TABEL, array_keys($kolomLama)));

    if ($mode === "cadangkan") {
        $file = $argv[2] ?? "";
        if ($file === "" || file_exists($file)) berhenti("isi nama file cadangan yang belum ada");
        $gz = gzopen($file, "wb6");
        if (!$gz) berhenti("file cadangan tidak bisa dibuat");
        gzwrite($gz, "-- Jalankan postgres.sql dulu, kosongkan tabelnya, lalu jalankan file ini.\nSET TIME ZONE 'UTC';\n");
        foreach ($tabelSalin as $t) {
            $n = 0;
            foreach (potongan($lama, $t, $kolomLama[$t]) as $baris) {
                foreach ($baris as $b) {
                    $nilai = array_map(fn($v) => $v === null ? "NULL" : $lama->quote((string) $v), $b);
                    gzwrite($gz, "INSERT INTO $t (" . implode(", ", array_keys($b)) . ") VALUES (" . implode(", ", $nilai) . ");\n");
                    $n++;
                }
            }
            if ($p = posisiUrutan($lama, $t)) {
                gzwrite($gz, "SELECT setval(pg_get_serial_sequence('$t', 'id'), {$p["last_value"]}, " . ($p["is_called"] ? "true" : "false") . ");\n");
            }
            printf("%-16s %6d baris\n", $t, $n);
        }
        gzclose($gz);
        echo "Cadangan tersimpan: $file (" . round(filesize($file) / 1024) . " KB)\n";
        exit;
    }

    $baru = sambung(alamat("SUPABASE_DB_URL", ".env.supabase"));
    $info = $baru->query("SELECT current_schema() AS schema, current_user AS nama")->fetch();
    // Schema public dipakai v2 dan bisa dibaca lewat API Supabase, jadi data v1 tidak boleh masuk ke sana
    if (!$info["schema"] || $info["schema"] === "public") {
        berhenti("alamat Supabase memakai user {$info["nama"]} dengan schema '{$info["schema"]}'. Pakai user zimo_v1 yang punya schema sendiri.");
    }
    echo "Tujuan: schema {$info["schema"]}, user {$info["nama"]}\n\n";

    if ($mode === "cek") {
        $kolomBaru = kolomTabel($baru);
        printf("%-16s %10s %10s\n", "tabel", "lama", "supabase");
        foreach ($tabelSalin as $t) {
            $n = isset($kolomBaru[$t]) ? $baru->query("SELECT COUNT(*) FROM $t")->fetchColumn() : "-";
            printf("%-16s %10d %10s\n", $t, $lama->query("SELECT COUNT(*) FROM $t")->fetchColumn(), $n);
        }
        exit;
    }

    // Semua perubahan di Supabase berlaku sekaligus, atau tidak sama sekali
    $baru->beginTransaction();
    $baru->exec("SET LOCAL TIME ZONE 'UTC'");
    $sudahAda = isset(kolomTabel($baru)["users"]);
    if ($sudahAda) {
        if ($mode === "salin" && $baru->query("SELECT COUNT(*) FROM users")->fetchColumn() > 0) {
            berhenti("Supabase sudah berisi data user v1. Pakai 'ulang' kalau memang mau disalin lagi.");
        }
    }
    $baru->exec(file_get_contents(__DIR__ . "/postgres.sql"));
    $kolomBaru = kolomTabel($baru);
    foreach ($tabelSalin as $t) {
        $beda = array_diff($kolomLama[$t], $kolomBaru[$t] ?? []);
        if ($beda) berhenti("kolom " . implode(", ", $beda) . " di tabel $t belum ada di postgres.sql");
        // Kalau Supabase punya data lebih baru, berarti sudah dipakai: jangan ditimpa
        $kunci = kunci($t);
        $maksLama = (int) $lama->query("SELECT COALESCE(MAX($kunci), 0) FROM $t")->fetchColumn();
        $maksBaru = (int) $baru->query("SELECT COALESCE(MAX($kunci), 0) FROM $t")->fetchColumn();
        if ($sudahAda && $t !== "login_gagal" && $maksBaru > $maksLama) {
            berhenti("tabel $t di Supabase punya data yang lebih baru daripada database lama. Tidak ada yang diubah.");
        }
    }
    $baru->exec("TRUNCATE " . implode(", ", TABEL));

    foreach ($tabelSalin as $t) {
        $kolom = $kolomLama[$t];
        $satu = "(" . implode(", ", array_fill(0, count($kolom), "?")) . ")";
        foreach (potongan($lama, $t, $kolom) as $baris) {
            $stmt = $baru->prepare("INSERT INTO $t (" . implode(", ", $kolom) . ") VALUES " . implode(", ", array_fill(0, count($baris), $satu)));
            $stmt->execute(array_merge(...array_map("array_values", $baris)));
        }
        if ($p = posisiUrutan($lama, $t)) {
            $baru->query("SELECT setval(pg_get_serial_sequence('$t', 'id'), {$p["last_value"]}, " . ($p["is_called"] ? "true" : "false") . ")");
        }
    }

    printf("%-16s %8s %8s  %s\n", "tabel", "lama", "supabase", "isi");
    $semuaSama = true;
    foreach ($tabelSalin as $t) {
        $a = ringkas($lama, $t, $kolomLama[$t]);
        $b = ringkas($baru, $t, $kolomLama[$t]);
        $sama = $a == $b;
        $semuaSama = $semuaSama && $sama;
        printf("%-16s %8d %8d  %s\n", $t, $a["jumlah"], $b["jumlah"], $sama ? "sama" : "BEDA");
    }
    if (!$semuaSama) berhenti("isi tidak sama, semua perubahan di Supabase dibatalkan.");
    // Pooler bisa berganti koneksi di tengah jalan, jadi zona waktu ditetapkan di user-nya
    $baru->exec("ALTER ROLE CURRENT_USER SET timezone = 'Asia/Jakarta'");
    $baru->commit();
    echo "\nSELESAI: semua data tersalin dan isinya sama persis.\n";
} catch (Throwable $e) {
    berhenti($e->getMessage());
}
