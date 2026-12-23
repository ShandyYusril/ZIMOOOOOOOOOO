<?php

// Satu catatan per pengguna per hari. Membuka aplikasi atau menyelesaikan quest
// akan menyalakan api streak tanpa membuat baris ganda.
function catatStreak($userId)
{
    if (!ambilSatu("SELECT id FROM catatan_harian WHERE user_id = ? AND tanggal = CURRENT_DATE AND jenis = 'streak' LIMIT 1", "i", $userId)) {
        jalankan("INSERT INTO catatan_harian (user_id, tanggal, jenis, jumlah) VALUES (?, CURRENT_DATE, 'streak', 1)", "i", $userId);
    }
}

function dataStreak($userId)
{
    $baris = ambilSemua(
        "SELECT tanggal FROM catatan_harian WHERE user_id = ? AND jenis = 'streak' ORDER BY tanggal DESC",
        "i",
        $userId
    );
    $tanggal = [];
    foreach ($baris as $b) {
        $tanggal[(string) $b["tanggal"]] = true;
    }

    $hariIni = new DateTimeImmutable("today");
    $kodeHariIni = $hariIni->format("Y-m-d");
    $aktif = isset($tanggal[$kodeHariIni]);

    $hari = 0;
    $cursor = $hariIni;
    while (isset($tanggal[$cursor->format("Y-m-d")])) {
        $hari++;
        $cursor = $cursor->modify("-1 day");
    }

    $semua = array_keys($tanggal);
    sort($semua);
    $terbaik = 0;
    $rangkaian = 0;
    $sebelumnya = null;
    foreach ($semua as $kode) {
        $tanggalSekarang = new DateTimeImmutable($kode);
        if ($sebelumnya !== null && $tanggalSekarang->diff($sebelumnya)->days === 1) {
            $rangkaian++;
        } else {
            $rangkaian = 1;
        }
        $terbaik = max($terbaik, $rangkaian);
        $sebelumnya = $tanggalSekarang;
    }

    $duaHariLalu = $hariIni->modify("-2 days")->format("Y-m-d");
    $bisaPulihkan = !$aktif && isset($tanggal[$duaHariLalu]);

    return [
        "aktif" => $aktif,
        "hari" => $hari,
        "terbaik" => $terbaik,
        "sudah_hari_ini" => $aktif,
        "bisa_pulihkan" => $bisaPulihkan,
        "terakhir" => $semua ? end($semua) : null,
    ];
}
