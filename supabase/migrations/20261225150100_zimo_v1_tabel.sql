-- 2/4. Tabel, index, katalog, dan Row Level Security Zimo v1 di schema `zimo_v1`.
-- Bagian tabel dan katalog disalin dari backend/db_sql/postgres.sql. Kalau file itu berubah,
-- buat migrasi baru di folder ini, jangan mengubah migrasi yang sudah dijalankan.
-- Berisi data katalog saja, tanpa data pengguna. Aman dijalankan ulang.

-- Semua tabel harus dimiliki zimo_v1, karena backend dan pindah.php masuk sebagai user itu
set role zimo_v1;
set search_path = zimo_v1;

CREATE TABLE IF NOT EXISTS catatan_harian (
  id SERIAL PRIMARY KEY,
  user_id integer NOT NULL,
  tanggal date NOT NULL,
  jenis varchar(10) NOT NULL,
  jumlah integer NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_catatan_harian_user_id ON catatan_harian (user_id);

CREATE TABLE IF NOT EXISTS informasi (
  id SERIAL PRIMARY KEY,
  ikon varchar(10) NOT NULL,
  judul_id varchar(200) NOT NULL,
  judul_en varchar(200) NOT NULL,
  isi_id text NOT NULL,
  isi_en text NOT NULL,
  fakta smallint NOT NULL
);

CREATE TABLE IF NOT EXISTS item (
  id SERIAL PRIMARY KEY,
  jenis varchar(10) NOT NULL,
  kode varchar(20) NOT NULL DEFAULT '',
  nama_id varchar(50) NOT NULL,
  nama_en varchar(50) NOT NULL,
  warna varchar(30) NOT NULL DEFAULT '',
  posisi varchar(10) NOT NULL DEFAULT '',
  harga integer NOT NULL
);

CREATE TABLE IF NOT EXISTS item_user (
  id SERIAL PRIMARY KEY,
  user_id integer NOT NULL,
  item_id integer NOT NULL,
  dipakai smallint NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_item_user_user_id ON item_user (user_id);

CREATE TABLE IF NOT EXISTS makan (
  id SERIAL PRIMARY KEY,
  user_id integer NOT NULL,
  jenis varchar(10) NOT NULL,
  menu varchar(100) NOT NULL,
  kalori integer NOT NULL,
  protein decimal(6,1) NOT NULL,
  lemak decimal(6,1) NOT NULL,
  karbo decimal(6,1) NOT NULL,
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_makan_user_id ON makan (user_id);

CREATE TABLE IF NOT EXISTS makanan (
  id SERIAL PRIMARY KEY,
  kategori varchar(10) NOT NULL,
  nama_id varchar(80) NOT NULL,
  nama_en varchar(80) NOT NULL,
  ikon varchar(10) NOT NULL,
  foto varchar(30) NOT NULL DEFAULT '',
  kalori decimal(6,1) NOT NULL,
  protein decimal(5,1) NOT NULL,
  lemak decimal(5,1) NOT NULL,
  karbo decimal(5,1) NOT NULL
);

CREATE TABLE IF NOT EXISTS makan_item (
  id SERIAL PRIMARY KEY,
  makan_id integer NOT NULL,
  nama varchar(80) NOT NULL,
  kategori varchar(10) NOT NULL DEFAULT '',
  gram integer NOT NULL,
  kalori integer NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_makan_item_makan_id ON makan_item (makan_id);

CREATE TABLE IF NOT EXISTS olahraga (
  id SERIAL PRIMARY KEY,
  nama_id varchar(50) NOT NULL,
  nama_en varchar(50) NOT NULL,
  ikon varchar(30) NOT NULL,
  met decimal(3,1) NOT NULL
);

CREATE TABLE IF NOT EXISTS olahraga_log (
  id SERIAL PRIMARY KEY,
  user_id integer NOT NULL,
  olahraga_id integer NOT NULL,
  menit integer NOT NULL,
  kalori integer NOT NULL,
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_olahraga_log_user_id ON olahraga_log (user_id);

CREATE TABLE IF NOT EXISTS quest (
  id SERIAL PRIMARY KEY,
  kode varchar(10) NOT NULL,
  judul_id varchar(100) NOT NULL,
  judul_en varchar(100) NOT NULL,
  target integer NOT NULL,
  hadiah integer NOT NULL
);

CREATE TABLE IF NOT EXISTS quest_klaim (
  id SERIAL PRIMARY KEY,
  user_id integer NOT NULL,
  quest_id integer NOT NULL,
  tanggal date NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_quest_klaim_user_id ON quest_klaim (user_id);

CREATE TABLE IF NOT EXISTS survei (
  id SERIAL PRIMARY KEY,
  user_id integer NOT NULL,
  usia integer NOT NULL,
  gender char(1) NOT NULL,
  tinggi integer NOT NULL,
  berat decimal(5,1) NOT NULL,
  aktivitas varchar(10) NOT NULL,
  alergi varchar(200) NOT NULL DEFAULT '',
  kesemutan smallint NOT NULL DEFAULT 0,
  kulit_kering smallint NOT NULL DEFAULT 0,
  sayur varchar(10) NOT NULL,
  minuman varchar(10) NOT NULL,
  risiko_anemia smallint NOT NULL DEFAULT 0,
  imt decimal(4,1) NOT NULL,
  status varchar(10) NOT NULL,
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_survei_user_id ON survei (user_id);

CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  nama varchar(100) NOT NULL,
  email varchar(100) NOT NULL,
  password varchar(255) DEFAULT NULL,
  google_id varchar(100) DEFAULT NULL,
  nama_karakter varchar(50) NOT NULL DEFAULT '',
  koin integer NOT NULL DEFAULT 5000,
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (email)
);
CREATE INDEX IF NOT EXISTS idx_users_google_id ON users (google_id);

CREATE TABLE IF NOT EXISTS pertemanan (
  id SERIAL PRIMARY KEY,
  pengirim_id integer NOT NULL,
  penerima_id integer NOT NULL,
  status varchar(10) NOT NULL DEFAULT 'menunggu',
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_pertemanan_pengirim_id ON pertemanan (pengirim_id);
CREATE INDEX IF NOT EXISTS idx_pertemanan_penerima_id ON pertemanan (penerima_id);

CREATE TABLE IF NOT EXISTS instan (
  id SERIAL PRIMARY KEY,
  user_id integer NOT NULL,
  foto varchar(255) NOT NULL,
  caption varchar(200) NOT NULL DEFAULT '',
  kalori integer NOT NULL DEFAULT 0,
  protein decimal(6,1) NOT NULL DEFAULT 0.0,
  lemak decimal(6,1) NOT NULL DEFAULT 0.0,
  karbo decimal(6,1) NOT NULL DEFAULT 0.0,
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_instan_user_id ON instan (user_id);
CREATE INDEX IF NOT EXISTS idx_instan_created_at ON instan (created_at);

CREATE TABLE IF NOT EXISTS instan_item (
  id SERIAL PRIMARY KEY,
  instan_id integer NOT NULL,
  nama varchar(100) NOT NULL,
  gram integer NOT NULL,
  kalori integer NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_instan_item_instan_id ON instan_item (instan_id);

CREATE TABLE IF NOT EXISTS instan_suka (
  id SERIAL PRIMARY KEY,
  instan_id integer NOT NULL,
  user_id integer NOT NULL,
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (instan_id, user_id)
);

CREATE TABLE IF NOT EXISTS instan_dilihat (
  id SERIAL PRIMARY KEY,
  instan_id integer NOT NULL,
  user_id integer NOT NULL,
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (instan_id, user_id)
);

CREATE TABLE IF NOT EXISTS pesan (
  id SERIAL PRIMARY KEY,
  pengirim_id integer NOT NULL,
  penerima_id integer NOT NULL,
  instan_id integer DEFAULT NULL,
  isi varchar(500) NOT NULL,
  dibaca smallint NOT NULL DEFAULT 0,
  created_at timestamptz DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_pesan_pengirim_id ON pesan (pengirim_id);
CREATE INDEX IF NOT EXISTS idx_pesan_penerima_id ON pesan (penerima_id);
CREATE INDEX IF NOT EXISTS idx_pesan_instan_id ON pesan (instan_id);

-- Isi foto Instan (base64). Vercel tidak punya penyimpanan file permanen
CREATE TABLE IF NOT EXISTS instan_foto (
  instan_id integer PRIMARY KEY,
  data text NOT NULL,
  mime varchar(30) NOT NULL DEFAULT 'image/jpeg'
);

-- Pembatas percobaan login (helpers/batas.php)
CREATE TABLE IF NOT EXISTS login_gagal (
  id SERIAL PRIMARY KEY,
  kunci_akun char(64) NOT NULL,
  kunci_ip char(64) NOT NULL,
  waktu integer NOT NULL
);

INSERT INTO informasi (id, ikon, judul_id, judul_en, isi_id, isi_en, fakta) VALUES
  (1, '🥗', 'Sayur yang baik adalah sayur yang minim pengolahan.', 'The best vegetables are those with minimal processing.', 'Buah dan sayur yang diproses secara minimal dianggap lebih baik karena tetap menjaga kandungan gizi, rasa alami, dan kesegarannya. Proses berlebih seperti pemanasan atau penambahan bahan kimia bisa merusak vitamin, senyawa alami, dan mikroba baik yang penting bagi kesehatan.', 'Minimally processed fruits and vegetables are considered better because they keep their nutrients, natural taste, and freshness. Excessive processing such as heating or adding chemicals can destroy vitamins, natural compounds, and good microbes that matter for health.', 1),
  (2, '🍵', 'Minum teh setelah makan dapat menyebabkan anemia.', 'Drinking tea after a meal can cause anemia.', 'Teh, kopi, dan matcha mengandung tanin yang menghambat penyerapan zat besi dari makanan. Jika dilakukan terus-menerus, risiko kekurangan zat besi dan anemia meningkat. Beri jeda sekitar 1-2 jam setelah makan sebelum minum teh.', 'Tea, coffee, and matcha contain tannins that block iron absorption from food. Done constantly, this raises the risk of iron deficiency and anemia. Wait about 1-2 hours after a meal before drinking tea.', 1),
  (3, '🥬', 'Sayuran hijau banyak mengandung zat besi.', 'Green vegetables are rich in iron.', 'Bayam, kangkung, dan brokoli mengandung zat besi nabati. Padukan dengan makanan kaya vitamin C seperti jeruk agar penyerapannya lebih baik.', 'Spinach, water spinach, and broccoli contain plant-based iron. Pair them with vitamin C rich foods such as oranges for better absorption.', 1),
  (4, '🍞', 'Roti gandum utuh lebih sehat daripada nasi putih.', 'Whole wheat bread is healthier than white rice.', 'Roti gandum utuh mengandung lebih banyak serat dan mikronutrien sehingga membuat kenyang lebih lama. Namun nasi putih tetap boleh dimakan dengan porsi seimbang.', 'Whole wheat bread has more fibre and micronutrients, keeping you full for longer. White rice is still fine in balanced portions.', 1),
  (5, '🍽️', 'Pedoman gizi seimbang adalah 4 sehat 5 sempurna.', 'The balanced nutrition guideline is still 4 healthy 5 perfect.', 'Semboyan 4 sehat 5 sempurna sudah digantikan oleh Pedoman Gizi Seimbang (Isi Piringku) sejak 2014. Pedoman baru menekankan keragaman makanan, aktivitas fisik, kebersihan, dan memantau berat badan.', 'The 4 healthy 5 perfect slogan was replaced by the Balanced Nutrition Guideline (My Plate) in 2014. The new guideline stresses food variety, physical activity, hygiene, and monitoring body weight.', 0),
  (6, '⚽', 'Kalau olahraga artinya bisa bebas makan.', 'If you exercise, you can eat anything you want.', 'Olahraga membakar kalori, tetapi makanan tinggi gula, lemak, dan garam tetap berdampak buruk bagi kesehatan. Satu bungkus camilan bisa menggantikan kalori yang terbakar dalam 30 menit olahraga.', 'Exercise burns calories, but foods high in sugar, fat, and salt still harm your health. One bag of snacks can replace the calories burned in 30 minutes of exercise.', 0),
  (7, '🍳', 'Melewatkan sarapan membantu menurunkan berat badan.', 'Skipping breakfast helps you lose weight.', 'Melewatkan sarapan justru membuat lapar berlebihan dan cenderung makan lebih banyak di siang hari. Sarapan bergizi menjaga energi dan konsentrasi.', 'Skipping breakfast often leads to overeating later in the day. A nutritious breakfast keeps your energy and concentration up.', 0),
  (8, '💧', 'Minum air putih cukup membantu konsentrasi.', 'Drinking enough water helps concentration.', 'Kekurangan cairan sedikit saja dapat menurunkan fokus dan membuat cepat lelah. Usahakan minum sekitar 8 gelas air putih per hari.', 'Even mild dehydration can lower focus and cause tiredness. Aim for about 8 glasses of water per day.', 1),
  (9, '🧂', 'Gula dan garam berlebih meningkatkan risiko penyakit.', 'Too much sugar and salt raises disease risk.', 'Konsumsi gula berlebih berkaitan dengan diabetes dan obesitas, sedangkan garam berlebih berkaitan dengan tekanan darah tinggi. Batasi gula, garam, dan lemak dalam makanan sehari-hari.', 'Excess sugar is linked to diabetes and obesity, while excess salt is linked to high blood pressure. Limit sugar, salt, and fat in your daily meals.', 1)
ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('informasi', 'id'), (SELECT MAX(id) FROM informasi));

INSERT INTO item (id, jenis, kode, nama_id, nama_en, warna, posisi, harga) VALUES
  (1, 'latar', '', 'Gunung Malam', 'Night Mountain', '#7B5EA7,#C9A8E0', '', 10000),
  (2, 'latar', '', 'Gunung Senja', 'Sunset Mountain', '#F6A04D,#FBD38D', '', 10000),
  (3, 'latar', '', 'Pantai Mint', 'Mint Coast', '#4FB6A9,#BFE9DF', '', 10000),
  (4, 'latar', '', 'Ngarai Merah Muda', 'Pink Canyon', '#E8798C,#F9C5CF', '', 10000),
  (5, 'latar', '', 'Hutan Malam', 'Night Forest', '#3E3A8C,#8E8BD6', '', 10000),
  (6, 'latar', '', 'Aurora', 'Aurora', '#C2185B,#F48FB1', '', 10000),
  (7, 'latar', '', 'Pinus Ungu', 'Purple Pines', '#9575CD,#D1C4E9', '', 10000),
  (8, 'latar', '', 'Pohon Merah Muda', 'Pink Tree', '#EC6FA5,#FAD0E3', '', 10000),
  (9, 'latar', '', 'Savana', 'Savanna', '#B5651D,#F0B96B', '', 10000),
  (10, 'baju', 'kemeja', 'Kemeja', 'Shirt', '', 'badan', 5000),
  (11, 'baju', 'gaun', 'Gaun', 'Dress', '', 'badan', 5000),
  (12, 'baju', 'celana', 'Celana Pendek', 'Shorts', '', 'kaki', 5000),
  (13, 'baju', 'kacamata', 'Kacamata', 'Sunglasses', '', 'wajah', 5000),
  (14, 'baju', 'topi', 'Topi', 'Hat', '', 'kepala', 5000),
  (15, 'baju', 'tas', 'Tas Tangan', 'Handbag', '', 'tangan', 5000),
  (16, 'baju', 'koper', 'Tas Kerja', 'Briefcase', '', 'tangan2', 5000),
  (17, 'baju', 'cincin', 'Cincin', 'Ring', '', 'jari', 5000),
  (18, 'baju', 'lipstik', 'Lipstik', 'Lipstick', '', 'mulut', 5000)
ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('item', 'id'), (SELECT MAX(id) FROM item));

INSERT INTO makanan (id, kategori, nama_id, nama_en, ikon, foto, kalori, protein, lemak, karbo) VALUES
  (1, 'buah', 'Apel', 'Apple', '🍎', 'apel', 52.0, 0.3, 0.2, 14.0),
  (2, 'buah', 'Pir', 'Pear', '🍐', 'pir', 57.0, 0.4, 0.1, 15.0),
  (3, 'buah', 'Pisang', 'Banana', '🍌', 'pisang', 89.0, 1.1, 0.3, 23.0),
  (4, 'buah', 'Beri Berian', 'Berries', '🫐', 'beri', 57.0, 0.7, 0.3, 14.0),
  (5, 'buah', 'Jeruk', 'Orange', '🍊', 'jeruk', 47.0, 0.9, 0.1, 12.0),
  (6, 'buah', 'Mangga', 'Mango', '🥭', 'mangga', 60.0, 0.8, 0.4, 15.0),
  (7, 'buah', 'Semangka', 'Watermelon', '🍉', 'semangka', 30.0, 0.6, 0.2, 8.0),
  (8, 'buah', 'Melon', 'Melon', '🍈', 'melon', 34.0, 0.8, 0.2, 8.0),
  (9, 'buah', 'Durian', 'Durian', '🥭', 'durian', 147.0, 1.5, 5.0, 27.0),
  (10, 'sayur', 'Wortel', 'Carrot', '🥕', 'wortel', 41.0, 0.9, 0.2, 10.0),
  (11, 'sayur', 'Brokoli', 'Broccoli', '🥦', 'brokoli', 34.0, 2.8, 0.4, 7.0),
  (12, 'sayur', 'Bayam', 'Spinach', '🥬', 'bayam', 23.0, 2.9, 0.4, 3.6),
  (13, 'sayur', 'Tomat', 'Tomato', '🍅', 'tomat', 18.0, 0.9, 0.2, 3.9),
  (14, 'sayur', 'Selada', 'Lettuce', '🥗', 'selada', 15.0, 1.4, 0.2, 2.9),
  (15, 'sayur', 'Jagung', 'Corn', '🌽', 'jagung', 96.0, 3.4, 1.5, 21.0),
  (16, 'sayur', 'Kangkung', 'Water spinach', '🌿', 'kangkung', 19.0, 3.0, 0.2, 3.0),
  (17, 'sayur', 'Timun', 'Cucumber', '🥒', 'timun', 15.0, 0.7, 0.1, 3.6),
  (18, 'karbo', 'Nasi Putih', 'White Rice', '🍚', 'nasi', 130.0, 2.7, 0.3, 28.0),
  (19, 'karbo', 'Kentang', 'Potato', '🥔', 'kentang', 77.0, 2.0, 0.1, 17.0),
  (20, 'karbo', 'Roti Gandum', 'Whole Wheat Bread', '🍞', 'roti', 247.0, 13.0, 3.4, 41.0),
  (21, 'karbo', 'Mie', 'Noodles', '🍜', 'mie', 138.0, 4.5, 2.1, 25.0),
  (22, 'karbo', 'Ubi', 'Sweet Potato', '🍠', 'ubi', 86.0, 1.6, 0.1, 20.0),
  (23, 'karbo', 'Oatmeal', 'Oatmeal', '🥣', 'oatmeal', 71.0, 2.5, 1.5, 12.0),
  (24, 'protein', 'Daging Ayam', 'Chicken', '🍗', 'ayam', 165.0, 31.0, 3.6, 0.0),
  (25, 'protein', 'Telur', 'Egg', '🥚', 'telur', 155.0, 13.0, 11.0, 1.1),
  (26, 'protein', 'Ikan Salmon', 'Salmon', '🐟', 'salmon', 208.0, 20.0, 13.0, 0.0),
  (27, 'protein', 'Tempe', 'Tempeh', '🟫', 'tempe', 193.0, 20.0, 11.0, 9.0),
  (28, 'protein', 'Tahu', 'Tofu', '⬜', 'tahu', 76.0, 8.0, 4.8, 1.9),
  (29, 'protein', 'Daging Sapi', 'Beef', '🥩', 'sapi', 250.0, 26.0, 15.0, 0.0),
  (30, 'protein', 'Udang', 'Shrimp', '🦐', 'udang', 99.0, 24.0, 0.3, 0.2),
  (31, 'protein', 'Kacang Merah', 'Kidney Beans', '🫘', 'kacang_merah', 127.0, 8.7, 0.5, 23.0),
  (32, 'minuman', 'Air Putih', 'Water', '💧', 'air', 0.0, 0.0, 0.0, 0.0),
  (33, 'minuman', 'Susu', 'Milk', '🥛', 'susu', 61.0, 3.2, 3.3, 4.8),
  (34, 'minuman', 'Jus Jeruk', 'Orange Juice', '🧃', 'jus_jeruk', 45.0, 0.7, 0.2, 10.0),
  (35, 'minuman', 'Teh Manis', 'Sweet Tea', '🍵', 'teh', 40.0, 0.0, 0.0, 10.0),
  (36, 'minuman', 'Kopi Hitam', 'Black Coffee', '☕', 'kopi', 1.0, 0.1, 0.0, 0.0),
  (37, 'minuman', 'Minuman Soda', 'Soda', '🥤', 'soda', 41.0, 0.0, 0.0, 10.6),
  (38, 'camilan', 'Biskuit', 'Biscuit', '🍪', 'biskuit', 430.0, 7.0, 18.0, 62.0),
  (39, 'camilan', 'Keripik', 'Chips', '🍟', 'keripik', 536.0, 7.0, 35.0, 53.0),
  (40, 'camilan', 'Coklat', 'Chocolate', '🍫', 'coklat', 546.0, 5.0, 31.0, 61.0),
  (41, 'camilan', 'Yogurt', 'Yogurt', '🍦', 'yogurt', 59.0, 3.5, 3.3, 4.7),
  (42, 'camilan', 'Kacang Tanah', 'Peanuts', '🥜', 'kacang_tanah', 567.0, 26.0, 49.0, 16.0)
ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('makanan', 'id'), (SELECT MAX(id) FROM makanan));

INSERT INTO olahraga (id, nama_id, nama_en, ikon, met) VALUES
  (1, 'Berjalan', 'Walking', 'directions_walk', 3.5),
  (2, 'Berlari', 'Running', 'directions_run', 9.8),
  (3, 'Bersepeda', 'Cycling', 'directions_bike', 7.5),
  (4, 'Berenang', 'Swimming', 'pool', 6.0),
  (5, 'Badminton', 'Badminton', 'sports_tennis', 5.5),
  (6, 'Lompat Tali', 'Jump Rope', 'sports_gymnastics', 11.0),
  (7, 'Treadmill', 'Treadmill', 'fitness_center', 8.0),
  (8, 'Meditasi', 'Meditation', 'self_improvement', 1.5),
  (9, 'Olahraga Lain', 'Other Sports', 'sports_martial_arts', 4.0)
ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('olahraga', 'id'), (SELECT MAX(id) FROM olahraga));

INSERT INTO quest (id, kode, judul_id, judul_en, target, hadiah) VALUES
  (1, 'tidur', 'Tidur cukup (minimal 7 jam)', 'Get enough sleep (minimum 7 hours)', 1, 2000),
  (2, 'sayur', 'Makan minimal 1 sayur hari ini', 'Eat at least 1 vegetable today', 1, 2000),
  (3, 'air', 'Minum 8 gelas air', 'Drink 8 glasses of water', 8, 3000),
  (4, 'olahraga', 'Aktivitas fisik 15 menit', 'Do 15 minutes of physical activity', 15, 3000),
  (5, 'manis', 'Hindari minuman manis hari ini', 'Avoid sugary drinks today', 1, 2000),
  (6, 'makan', 'Catat makananmu hari ini', 'Log your meals today', 3, 3000)
ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('quest', 'id'), (SELECT MAX(id) FROM quest));

-- Index tambahan: pembatas login mencari per IP + waktu, sisanya untuk relasi di migrasi 4
CREATE INDEX IF NOT EXISTS idx_login_gagal_kunci_ip_waktu ON login_gagal (kunci_ip, waktu);
CREATE INDEX IF NOT EXISTS idx_instan_suka_user_id ON instan_suka (user_id);
CREATE INDEX IF NOT EXISTS idx_instan_dilihat_user_id ON instan_dilihat (user_id);

-- Row Level Security. Login v1 memakai JWT buatan backend, bukan Supabase Auth, jadi auth.uid()
-- tidak ada artinya di sini. Pemeriksaan "ini data siapa" dilakukan di PHP, dan satu-satunya yang
-- boleh membaca/menulis tabel adalah user backend (zimo_v1). anon dan authenticated tidak punya
-- policy, jadi selalu ditolak.
do $$
declare
  t text;
begin
  foreach t in array array[
    'users', 'catatan_harian', 'informasi', 'item', 'item_user', 'makan', 'makanan', 'makan_item',
    'olahraga', 'olahraga_log', 'quest', 'quest_klaim', 'survei', 'pertemanan', 'instan',
    'instan_item', 'instan_suka', 'instan_dilihat', 'pesan', 'instan_foto', 'login_gagal'
  ] loop
    execute format('alter table zimo_v1.%I enable row level security', t);
    execute format('drop policy if exists hanya_backend on zimo_v1.%I', t);
    execute format('create policy hanya_backend on zimo_v1.%I for all to zimo_v1 using (true) with check (true)', t);
    execute format('revoke all on zimo_v1.%I from public, anon, authenticated', t);
  end loop;
end $$;

reset search_path;
reset role;
