-- Data awal katalog Liditune. Dibuat dari assets/seed/literatur.json
-- (sumber yang sama dengan mode demo aplikasi). Aman dijalankan ulang.

insert into public.literatur (id, urutan, judul, narator, kategori, ringkasan, transkrip)
values
  ('0b6f3c9e-1d2a-4c55-9f10-000000000001', 1, 'Dasar Pembaca Layar', 'Tim Liditune', 'dasar',
   'Mengenal pembaca layar TalkBack di Android: cara menyalakan, gestur dasar, dan cara berlatih dengan aman.',
   'Selamat datang di bab pertama Liditune, Dasar Pembaca Layar. Pembaca layar adalah perangkat lunak yang mengubah isi layar menjadi suara. Di ponsel Android, pembaca layar bawaannya bernama TalkBack. Di iPhone, namanya VoiceOver.

Untuk menyalakan TalkBack, buka Setelan, pilih Aksesibilitas, lalu pilih TalkBack dan aktifkan. Jika pintasan tombol volume sudah diaktifkan, Anda juga bisa menekan dan menahan kedua tombol volume selama sekitar tiga detik untuk menyalakan atau mematikan TalkBack.

Saat TalkBack menyala, cara menyentuh layar berubah. Sentuh layar satu kali untuk mendengar nama tombol atau tulisan di bawah jari. Geser satu jari ke kanan untuk pindah ke elemen berikutnya, dan geser ke kiri untuk kembali ke elemen sebelumnya. Untuk membuka atau menekan elemen yang sedang dipilih, ketuk dua kali di mana saja pada layar.

Untuk menggulir halaman yang panjang, geser dengan dua jari ke atas atau ke bawah. Jika suara terlalu panjang, ketuk layar dengan dua jari untuk menjeda, lalu ketuk lagi untuk melanjutkan.

Cara terbaik untuk menguasai TalkBack adalah berlatih sedikit setiap hari. Buka menu Tutorial dan bantuan di setelan TalkBack, lalu ikuti latihannya pelan-pelan. Di bab berikutnya, kita akan belajar memakai komputer dengan pembaca layar.'),
  ('0b6f3c9e-1d2a-4c55-9f10-000000000002', 2, 'Komputer Bicara Dasar', 'Tim Liditune', 'dasar',
   'Memakai komputer Windows dengan pembaca layar gratis NVDA dan pintasan papan ketik yang paling sering dipakai.',
   'Bab kedua, Komputer Bicara Dasar. Komputer juga bisa berbicara dengan bantuan pembaca layar. Untuk Windows, pembaca layar gratis yang populer adalah NVDA, singkatan dari NonVisual Desktop Access. NVDA bersifat sumber terbuka dan bisa diunduh dari situs resmi nvaccess.org.

Setelah dipasang, NVDA biasanya bisa dijalankan dengan pintasan Control, Alt, dan huruf N. Banyak perintah NVDA memakai tombol khusus yang disebut tombol NVDA. Secara bawaan, tombol NVDA adalah tombol Insert. Anda bisa mengubahnya menjadi Caps Lock di pengaturan NVDA.

Beberapa perintah yang penting diingat: tekan Control untuk menghentikan suara seketika. Tekan tombol NVDA dan panah bawah untuk membacakan semua isi dari posisi saat ini. Tekan tombol NVDA dan huruf T untuk mendengar judul jendela yang sedang aktif.

Untuk berpindah antar tombol dan kolom isian, gunakan tombol Tab, dan Shift Tab untuk mundur. Tekan Alt Tab untuk berpindah antar jendela, dan tombol Windows untuk membuka menu Start lalu ketik nama aplikasi yang dicari.

Windows juga memiliki pembaca layar bawaan bernama Narator, yang bisa dinyalakan dengan Control, tombol Windows, dan Enter. Pilih yang paling nyaman, lalu latih pintasan dasarnya sampai terbiasa.'),
  ('0b6f3c9e-1d2a-4c55-9f10-000000000003', 3, 'Navigasi Pembaca Layar', 'Tim Liditune', 'teknologi',
   'Menjelajah situs web dan aplikasi lebih cepat dengan melompat antar judul, tautan, tombol, dan kolom formulir.',
   'Bab ketiga, Navigasi Pembaca Layar. Membaca halaman web dari atas sampai bawah bisa memakan waktu lama. Kabar baiknya, halaman yang dibuat dengan baik memiliki struktur: ada judul, tautan, tombol, daftar, dan kolom formulir. Pembaca layar bisa melompat langsung ke bagian-bagian tersebut.

Di NVDA, saat membuka situs web, Anda berada dalam mode jelajah. Tekan huruf H untuk melompat ke judul berikutnya, atau angka satu sampai enam untuk judul dengan tingkat tertentu. Tekan K untuk tautan berikutnya, B untuk tombol, dan F untuk kolom formulir. Tambahkan Shift untuk bergerak mundur. Tekan tombol NVDA dan F7 untuk membuka daftar semua tautan dan judul di halaman.

Di TalkBack, gunakan kontrol membaca untuk memilih cara bergerak, misalnya per judul, per tautan, atau per kata. Setelah memilih, geser ke bawah atau ke atas untuk berpindah sesuai pilihan tersebut.

Saat mengisi formulir, dengarkan label setiap kolom dengan saksama. Jika muncul pesan kesalahan, pembaca layar biasanya akan mengumumkannya. Kembali ke kolom yang salah, perbaiki, lalu kirim ulang.

Jika sebuah situs sulit dipakai, itu bukan kesalahan Anda. Situs yang ramah disabilitas seharusnya mengikuti pedoman aksesibilitas web atau WCAG. Anda berhak meminta pemilik situs memperbaikinya.'),
  ('0b6f3c9e-1d2a-4c55-9f10-000000000004', 4, 'Keamanan Digital Harian', 'Tim Liditune', 'umum',
   'Kebiasaan aman sehari-hari: kata sandi kuat, menjaga kode OTP, verifikasi dua langkah, dan mewaspadai file APK kiriman.',
   'Bab keempat, Keamanan Digital Harian. Keamanan akun adalah bagian penting dari literasi digital. Mulailah dari kata sandi. Gunakan kata sandi yang panjang, minimal dua belas karakter. Cara mudahnya adalah memakai gabungan beberapa kata yang hanya Anda pahami. Jangan memakai kata sandi yang sama untuk banyak akun.

Kode OTP atau kode verifikasi yang dikirim lewat SMS dan WhatsApp bersifat rahasia. Jangan pernah memberikan kode ini kepada siapa pun, termasuk kepada orang yang mengaku sebagai petugas bank, kurir, atau keluarga. Petugas resmi tidak akan pernah meminta kode OTP Anda.

Aktifkan verifikasi dua langkah di WhatsApp, surel, dan media sosial. Dengan fitur ini, orang lain tetap tidak bisa masuk ke akun Anda meskipun mereka mengetahui kata sandinya.

Waspadai file dengan akhiran APK yang dikirim lewat pesan, misalnya yang mengaku sebagai undangan pernikahan, resi paket, atau tagihan. Membuka file seperti ini bisa memasang aplikasi berbahaya yang mencuri data. Pasang aplikasi hanya dari Play Store atau App Store.

Terakhir, pengguna pembaca layar perlu berhati-hati saat mengetik kata sandi di tempat umum. Gunakan earphone agar suara pembaca layar tidak terdengar orang lain, dan selalu kunci layar ponsel dengan PIN atau sidik jari.'),
  ('0b6f3c9e-1d2a-4c55-9f10-000000000005', 5, 'Mengenali Hoaks dan Penipuan Daring', 'Tim Liditune', 'umum',
   'Ciri-ciri hoaks dan modus penipuan yang sering beredar, cara memeriksa kebenarannya, dan langkah jika menjadi korban.',
   'Bab kelima, Mengenali Hoaks dan Penipuan Daring. Hoaks adalah informasi palsu yang sengaja dibuat seolah-olah benar. Ciri-cirinya antara lain judul yang memancing emosi, permintaan untuk segera menyebarkan pesan, dan sumber yang tidak jelas.

Sebelum mempercayai atau meneruskan pesan, berhentilah sejenak. Cari judul berita tersebut di mesin pencari dan periksa apakah media terpercaya juga memberitakannya. Anda juga bisa memeriksanya di situs cek fakta seperti cekfakta.com atau turnbackhoax.id.

Penipuan daring sering memakai modus yang mirip. Misalnya pesan yang menyatakan Anda menang undian tetapi harus membayar biaya terlebih dahulu, nomor baru yang mengaku sebagai anggota keluarga dan meminta transfer uang, atau tautan yang meminta Anda memasukkan data rekening.

Jika ragu, hubungi langsung orang atau lembaga yang bersangkutan melalui nomor resmi yang sudah Anda kenal, bukan nomor yang tercantum di pesan. Untuk bank, gunakan nomor layanan pelanggan yang tertera di balik kartu atau di aplikasi resmi.

Jika terlanjur menjadi korban, segera hubungi bank untuk memblokir rekening atau kartu, ganti kata sandi akun yang terdampak, lalu laporkan kejadiannya. Menceritakan pengalaman kepada orang terdekat juga membantu mereka agar tidak tertipu dengan modus yang sama.')
on conflict (id) do update set
  urutan = excluded.urutan,
  judul = excluded.judul,
  narator = excluded.narator,
  kategori = excluded.kategori,
  ringkasan = excluded.ringkasan,
  transkrip = excluded.transkrip;

-- Admin Utama pertama:
-- 1. Supabase Dashboard > Authentication > Users > Add user (centang Auto Confirm).
-- 2. Jalankan perintah di bawah dengan surel tersebut:
--
-- insert into public.pengelola (id, nama, email, peran)
-- select id, 'Nama Admin Utama', email, 'utama' from auth.users
-- where email = 'utama@liditune.id';
