<?php
// Query prepared statement ringkas. Contoh: ambilSemua("SELECT * FROM x WHERE id = ?", "i", $id)
function jalankan($sql, $tipe = "", ...$param)
{
    global $koneksi;
    $stmt = mysqli_prepare($koneksi, $sql);
    if ($tipe !== "") {
        mysqli_stmt_bind_param($stmt, $tipe, ...$param);
    }
    mysqli_stmt_execute($stmt);
    return $stmt;
}

function ambilSemua($sql, $tipe = "", ...$param)
{
    return mysqli_stmt_get_result(jalankan($sql, $tipe, ...$param))->fetch_all(MYSQLI_ASSOC);
}

function ambilSatu($sql, $tipe = "", ...$param)
{
    return mysqli_stmt_get_result(jalankan($sql, $tipe, ...$param))->fetch_assoc();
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
