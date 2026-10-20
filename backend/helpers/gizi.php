<?php
// Rumus gizi. Interval survei ulang (hari) dipakai beranda/data.php
const HARI_SURVEI_ULANG = 14;

function hitungImt($berat, $tinggi)
{
    $m = $tinggi / 100;
    return round($berat / ($m * $m), 1);
}

function statusImt($imt)
{
    if ($imt < 18.5) return "kurus";
    if ($imt < 25) return "normal";
    if ($imt < 30) return "berlebih";
    return "obesitas";
}

// Kebutuhan harian: BMR Mifflin-St Jeor x faktor aktivitas, makro 65% karbo / 20% lemak / 15% protein
function kebutuhanGizi($gender, $usia, $tinggi, $berat, $aktivitas)
{
    $bmr = 10 * $berat + 6.25 * $tinggi - 5 * $usia + ($gender === "L" ? 5 : -161);
    $faktor = ["ringan" => 1.375, "sedang" => 1.55, "berat" => 1.725][$aktivitas] ?? 1.55;
    $energi = round($bmr * $faktor);
    return [
        "energi" => (int) $energi,
        "protein" => (int) round($energi * 0.15 / 4),
        "lemak" => (int) round($energi * 0.20 / 9),
        "karbo" => (int) round($energi * 0.65 / 4),
    ];
}

// Skor gejala: kesemutan, kulit kering, jarang sayur, sering teh/kopi, perempuan. Skor >= 2 = berisiko
function risikoAnemia($gender, $kesemutan, $kulitKering, $sayur, $minuman)
{
    $skor = (int) $kesemutan + (int) $kulitKering;
    $skor += in_array($sayur, ["seminggu", "sebulan"]) ? 1 : 0;
    $skor += in_array($minuman, ["setiap", "3x"]) ? 1 : 0;
    $skor += $gender === "P" ? 1 : 0;
    return $skor >= 2 ? 1 : 0;
}

// Baris tabel survei -> data siap kirim (tipe angka benar + ideal + kebutuhan harian)
function dataSurvei($s)
{
    $tinggi = (int) $s["tinggi"];
    $berat = (float) $s["berat"];
    return [
        "id" => (int) $s["id"],
        "usia" => (int) $s["usia"],
        "gender" => $s["gender"],
        "tinggi" => $tinggi,
        "berat" => $berat,
        "aktivitas" => $s["aktivitas"],
        "alergi" => $s["alergi"],
        "kesemutan" => (bool) $s["kesemutan"],
        "kulit_kering" => (bool) $s["kulit_kering"],
        "sayur" => $s["sayur"],
        "minuman" => $s["minuman"],
        "risiko_anemia" => (bool) $s["risiko_anemia"],
        "imt" => (float) $s["imt"],
        "status" => $s["status"],
        "ideal" => (int) round(23 * ($tinggi / 100) ** 2),
        "kebutuhan" => kebutuhanGizi($s["gender"], (int) $s["usia"], $tinggi, $berat, $s["aktivitas"]),
        "created_at" => $s["created_at"],
        "hari_lalu" => (int) floor((time() - strtotime($s["created_at"])) / 86400),
    ];
}
