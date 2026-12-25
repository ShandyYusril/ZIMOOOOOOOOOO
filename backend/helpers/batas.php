<?php
// Pembatas percobaan login: 5 kali gagal per email+IP atau 30 kali per IP dalam 15 menit.
const BATAS_MENIT = 15;
const BATAS_PER_AKUN = 5;
const BATAS_PER_IP = 30;

function ipPengunjung()
{
    // Header ini hanya bisa dipercaya di Vercel (ditulis ulang oleh Vercel); di server lain bisa dipalsukan
    if (getenv("VERCEL")) {
        $ip = $_SERVER["HTTP_X_REAL_IP"] ?? explode(",", $_SERVER["HTTP_X_FORWARDED_FOR"] ?? "")[0];
        if (trim($ip) !== "") return trim($ip);
    }
    return $_SERVER["REMOTE_ADDR"] ?? "";
}

// Email dan IP disimpan sebagai hash, bukan teks asli
function kunciBatas($email)
{
    $ip = ipPengunjung();
    return [hash("sha256", "akun|$email|$ip"), hash("sha256", "ip|$ip")];
}

// Tabel dibuat otomatis supaya database yang sudah berjalan tidak perlu migrasi manual
function siapkanTabelBatas()
{
    $id = ZIMO_DB_DRIVER === "pgsql" ? "SERIAL PRIMARY KEY" : "INT NOT NULL AUTO_INCREMENT PRIMARY KEY";
    jalankan("CREATE TABLE IF NOT EXISTS login_gagal (id $id, kunci_akun CHAR(64) NOT NULL, kunci_ip CHAR(64) NOT NULL, waktu INT NOT NULL)");
}

function pastikanBolehLogin($email)
{
    [$akun, $ip] = kunciBatas($email);
    $sejak = time() - BATAS_MENIT * 60;
    $sql = "SELECT COALESCE(SUM(CASE WHEN kunci_akun = ? THEN 1 ELSE 0 END), 0) AS akun, COUNT(*) AS ip FROM login_gagal WHERE kunci_ip = ? AND waktu > ?";
    try {
        $n = ambilSatu($sql, "ssi", $akun, $ip, $sejak);
    } catch (PDOException $e) {
        siapkanTabelBatas();
        $n = ambilSatu($sql, "ssi", $akun, $ip, $sejak);
    }
    if ((int) $n["akun"] >= BATAS_PER_AKUN || (int) $n["ip"] >= BATAS_PER_IP) {
        header("Retry-After: " . BATAS_MENIT * 60);
        kirim(["success" => false, "message" => "Terlalu banyak percobaan login, coba lagi " . BATAS_MENIT . " menit lagi"], 429);
    }
}

function catatLoginGagal($email)
{
    [$akun, $ip] = kunciBatas($email);
    jalankan("DELETE FROM login_gagal WHERE waktu < ?", "i", time() - BATAS_MENIT * 60);
    jalankan("INSERT INTO login_gagal (kunci_akun, kunci_ip, waktu) VALUES (?, ?, ?)", "ssi", $akun, $ip, time());
}

function hapusLoginGagal($email)
{
    jalankan("DELETE FROM login_gagal WHERE kunci_akun = ?", "s", kunciBatas($email)[0]);
}
