<?php
// Kunci API DeepSeek (https://platform.deepseek.com) ada di backend/rahasia.php
// (tidak ikut git). Salin dari backend/rahasia.contoh.php kalau belum ada.
$fileRahasia = __DIR__ . "/../rahasia.php";
if (is_file($fileRahasia)) require_once $fileRahasia;
if (!defined("DEEPSEEK_API_KEY")) {
    define("DEEPSEEK_API_KEY", getenv("DEEPSEEK_API_KEY") ?: "");
}
const DEEPSEEK_MODEL = "deepseek-flash";

// Kirim foto (base64 JPEG) + instruksi singkat ke DeepSeek vision.
// Return ["content" => teks, "error" => null] kalau sukses, atau ["content" => null, "error" => pesan].
function tanyaGambar($instruksi, $base64, $maxToken = 250)
{
    $ch = curl_init("https://api.deepseek.com/chat/completions");
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_POST => true,
        CURLOPT_TIMEOUT => 40,
        CURLOPT_HTTPHEADER => ["Content-Type: application/json", "Authorization: Bearer " . DEEPSEEK_API_KEY],
        CURLOPT_POSTFIELDS => json_encode([
            "model" => DEEPSEEK_MODEL,
            "thinking" => ["type" => "disabled"],
            "temperature" => 0,
            "max_tokens" => $maxToken,
            "response_format" => ["type" => "json_object"],
            "messages" => [[
                "role" => "user",
                "content" => [
                    ["type" => "text", "text" => $instruksi],
                    ["type" => "image_url", "image_url" => ["url" => "data:image/jpeg;base64," . $base64]],
                ],
            ]],
        ]),
    ]);
    $respon = curl_exec($ch);
    $curlError = curl_error($ch);
    $httpCode = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);

    if ($respon === false) {
        return ["content" => null, "error" => "Tidak bisa terhubung ke DeepSeek: " . $curlError];
    }
    $json = json_decode($respon, true);
    if (is_array($json) && isset($json["error"]["message"])) {
        return ["content" => null, "error" => "DeepSeek: " . $json["error"]["message"]];
    }
    $konten = $json["choices"][0]["message"]["content"] ?? null;
    if (!is_string($konten) || $konten === "") {
        return ["content" => null, "error" => "Respon DeepSeek tidak valid (HTTP " . $httpCode . ")"];
    }
    return ["content" => $konten, "error" => null];
}
