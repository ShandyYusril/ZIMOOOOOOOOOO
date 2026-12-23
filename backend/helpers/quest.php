<?php
// Progres quest hari ini. tidur/air/manis dicatat manual (catatan_harian), sisanya dihitung dari data lain
function progresQuest($userId, $kode)
{
    switch ($kode) {
        case "sayur":
            $sql = "SELECT COUNT(*) AS n FROM makan_item i JOIN makan m ON m.id = i.makan_id WHERE m.user_id = ? AND i.kategori = 'sayur' AND DATE(m.created_at) = CURRENT_DATE";
            break;
        case "olahraga":
            $sql = "SELECT COALESCE(SUM(menit), 0) AS n FROM olahraga_log WHERE user_id = ? AND DATE(created_at) = CURRENT_DATE";
            break;
        case "makan":
            $sql = "SELECT COUNT(*) AS n FROM makan WHERE user_id = ? AND DATE(created_at) = CURRENT_DATE";
            break;
        default:
            return (int) ambilSatu("SELECT COALESCE(SUM(jumlah), 0) AS n FROM catatan_harian WHERE user_id = ? AND tanggal = CURRENT_DATE AND jenis = ?", "is", $userId, $kode)["n"];
    }
    return (int) ambilSatu($sql, "i", $userId)["n"];
}
