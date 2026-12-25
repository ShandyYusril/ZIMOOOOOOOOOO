<?php
// Query prepared statement ringkas. Contoh: ambilSemua("SELECT * FROM x WHERE id = ?", "i", $id)
function jalankan($sql, $tipe = "", ...$param)
{
    global $koneksi;
    $stmt = $koneksi->prepare($sql);
    $panjang = strlen($tipe);
    for ($i = 0; $i < $panjang; $i++) {
        $nilai = $param[$i] ?? null;
        if ($tipe[$i] === "i") {
            $stmt->bindValue($i + 1, (int) $nilai, PDO::PARAM_INT);
        } else {
            $stmt->bindValue($i + 1, $nilai, $nilai === null ? PDO::PARAM_NULL : PDO::PARAM_STR);
        }
    }
    $stmt->execute();
    return $stmt;
}

function ambilSemua($sql, $tipe = "", ...$param)
{
    return jalankan($sql, $tipe, ...$param)->fetchAll(PDO::FETCH_ASSOC);
}

function ambilSatu($sql, $tipe = "", ...$param)
{
    $row = jalankan($sql, $tipe, ...$param)->fetch(PDO::FETCH_ASSOC);
    return $row === false ? null : $row;
}

// INSERT yang melewati baris duplikat (MySQL dan PostgreSQL punya sintaks berbeda)
function sisipkanUnik($tabelKolomNilai, $tipe = "", ...$param)
{
    $sql = ZIMO_DB_DRIVER === "pgsql"
        ? "INSERT INTO $tabelKolomNilai ON CONFLICT DO NOTHING"
        : "INSERT IGNORE INTO $tabelKolomNilai";
    return jalankan($sql, $tipe, ...$param);
}

// INSERT satu baris ke tabel yang punya kolom id, hasilnya id baris itu.
// Di PostgreSQL id diambil dari INSERT itu sendiri: lastInsertId() bisa tertukar dengan milik
// orang lain kalau koneksi lewat pooler (Neon, Supabase).
function sisipkan($sql, $tipe = "", ...$param)
{
    global $koneksi;
    if (ZIMO_DB_DRIVER === "pgsql") {
        return (int) jalankan("$sql RETURNING id", $tipe, ...$param)->fetchColumn();
    }
    jalankan($sql, $tipe, ...$param);
    return (int) $koneksi->lastInsertId();
}

function jumlahBaris($stmt)
{
    return $stmt->rowCount();
}

// Data user untuk dikirim ke Flutter (tanpa password)
function dataUser($userId)
{
    $user = ambilSatu("SELECT id, nama, email, nama_karakter, koin, password IS NOT NULL AS punya_password FROM users WHERE id = ?", "i", $userId);
    if (!$user) {
        kirim(["success" => false, "message" => "User tidak ditemukan"], 401);
    }
    $user["id"] = (int) $user["id"];
    $user["koin"] = (int) $user["koin"];
    $user["punya_password"] = (bool) $user["punya_password"];
    return $user;
}

function tambahKoin($userId, $jumlah)
{
    jalankan("UPDATE users SET koin = koin + ? WHERE id = ?", "ii", $jumlah, $userId);
}
