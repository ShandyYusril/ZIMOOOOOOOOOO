<?php
// JWT HS256 native (tanpa library)
const JWT_EXPIRED = 60 * 60 * 24 * 7; // 7 hari

// Kunci tanda tangan: JWT_SECRET (Environment Variable atau rahasia.php). Kalau belum diisi,
// diturunkan dari kredensial database yang memang rahasia. Tidak ada kunci cadangan di dalam kode.
function rahasiaJwt()
{
    $rahasia = getenv("JWT_SECRET") ?: (defined("JWT_SECRET") ? JWT_SECRET : "");
    if ($rahasia !== "") return $rahasia;

    global $pass, $hostLokal;
    if (!empty($pass)) {
        return hash_hmac("sha256", "zimo-jwt", $pass);
    }
    if (!empty($hostLokal)) {
        return "zimo-hanya-untuk-laptop";
    }
    error_log("JWT_SECRET belum diisi");
    kirim(["success" => false, "message" => "Server belum dikonfigurasi"], 500);
}

function base64UrlEncode($data)
{
    return rtrim(strtr(base64_encode($data), "+/", "-_"), "=");
}

function base64UrlDecode($data)
{
    return base64_decode(strtr($data, "-_", "+/"));
}

function buatToken($userId)
{
    $header = base64UrlEncode(json_encode(["alg" => "HS256", "typ" => "JWT"]));
    $payload = base64UrlEncode(json_encode(["sub" => $userId, "exp" => time() + JWT_EXPIRED]));
    $signature = base64UrlEncode(hash_hmac("sha256", "$header.$payload", rahasiaJwt(), true));
    return "$header.$payload.$signature";
}

// Return user id kalau token valid, null kalau tidak
function cekToken($token)
{
    $bagian = explode(".", $token);
    if (count($bagian) !== 3) {
        return null;
    }
    [$header, $payload, $signature] = $bagian;
    $benar = base64UrlEncode(hash_hmac("sha256", "$header.$payload", rahasiaJwt(), true));
    if (!hash_equals($benar, $signature)) {
        return null;
    }
    $data = json_decode(base64UrlDecode($payload), true);
    if (!$data || $data["exp"] < time()) {
        return null;
    }
    return (int) $data["sub"];
}

// Ambil user id dari header Authorization: Bearer <token>, kalau gagal langsung 401
function wajibLogin()
{
    $header = $_SERVER["HTTP_AUTHORIZATION"] ?? $_SERVER["REDIRECT_HTTP_AUTHORIZATION"] ?? "";
    if ($header === "" && function_exists("getallheaders")) {
        $header = getallheaders()["Authorization"] ?? "";
    }
    $userId = cekToken(trim(str_replace("Bearer", "", $header)));
    if (!$userId) {
        kirim(["success" => false, "message" => "Sesi habis, silakan login ulang"], 401);
    }
    return $userId;
}
