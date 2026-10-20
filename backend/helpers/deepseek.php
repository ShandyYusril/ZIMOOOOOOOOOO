<?php
// Kunci API DeepSeek (https://platform.deepseek.com). Jangan dibagikan / di-upload ke repo publik
const DEEPSEEK_API_KEY = "sk-isi-api-key-deepseek-disini";
const DEEPSEEK_MODEL = "deepseek-flash";

// Kirim foto (base64 JPEG) + instruksi singkat ke DeepSeek vision. Return teks balasan, null kalau gagal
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
    curl_close($ch);
    return $respon ? (json_decode($respon, true)["choices"][0]["message"]["content"] ?? null) : null;
}
