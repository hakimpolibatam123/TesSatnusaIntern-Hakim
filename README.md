<img width="401" height="873" alt="image" src="https://github.com/user-attachments/assets/3cab34e0-3f16-4a67-93a9-e475ba1426da" />Aplikasi ini menggunakan setState().

Alasan pemilihan setState():
- Data tidak perlu dibagikan antar screen
- Tidak memerlukan dependency tambahan
- Cukup efisien untuk kebutuhan project ini

Jadi alur aplikasi ini cukup simpel. Waktu pertama dibuka, ada splash screen sebentar, terus langsung masuk ke halaman utama yang nampilin daftar pengguna.
Nah di halaman utama ini, aplikasi langsung otomatis ambil data dari API JSONPlaceholder. Sambil nunggu datanya masuk, saya kasih efek shimmer biar user tau kalau lagi loading — bukan cuma lingkaran putar biasa. Kalau datanya berhasil masuk ya langsung tampil, kalau internetnya mati ada tampilan khusus yang kasih tau koneksi terputus plus ada tombol buat coba lagi. Ada juga fitur search yang bisa filter nama atau email langsung dari data yang sudah ada, jadi tidak perlu panggil API lagi.
Kalau user klik salah satu pengguna, masuk ke halaman detail yang langsung ambil postingan milik pengguna itu dari API.
Di sini user bisa tambah, edit, sama hapus postingan. Yang saya cukup bangga adalah fitur tambah postingannya — waktu user simpan, datanya langsung muncul di paling atas tanpa nunggu API selesai dulu. Ini yang namanya Optimistic UI Update. Tapi kalau ternyata API-nya gagal, datanya otomatis hilang lagi dari tampilan — ini rollback-nya.
Untuk hapus, saya sengaja kasih dialog konfirmasi dulu biar user tidak salah hapus. Dan setiap aksi yang berhasil ada snackbar hijau yang muncul sebagai konfirmasi ke user."

<img width="401" height="873" alt="Screenshot 2026-06-29 014929" src="https://github.com/user-attachments/assets/aa8f5ef1-0147-4899-b0ad-c82ac4df1f6d" />

<img width="397" height="863" alt="image" src="https://github.com/user-attachments/assets/b52815ec-1f98-44e1-aca7-8efad4d7ad59" />

<img width="417" height="875" alt="image" src="https://github.com/user-attachments/assets/63e5e08b-7265-4bc1-9810-c4378e8f8853" />

<img width="412" height="875" alt="image" src="https://github.com/user-attachments/assets/2564201b-4a8b-495b-b8e0-27a505c0d970" />

