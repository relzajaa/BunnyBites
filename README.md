# Bunny Bites

**Bunny Bites** adalah game edukasi puzzle berbasis algoritma yang dibuat menggunakan **Godot Engine 4.7**. Pemain membantu seekor kelinci lucu menyusun urutan perintah langkah demi langkah untuk melewati rintangan, mengumpulkan bintang, dan mencapai wortel tujuan.

**Dibuat oleh Kelompok 2C**

## Fitur Utama
- **Susun Perintah Algoritma**: Pemain menyusun instruksi gerakan (`KIRI`, `ATAS`, `BAWAH`, `KANAN`) pada panel perintah hingga 7 langkah lalu menekan **MULAI** untuk mengeksekusi gerakan kelinci.
- **Sistem Level Progresif**: Tersedia beberapa level dengan tingkat kesulitan dan tata letak rintangan yang berbeda, dilengkapi layar pemilihan level (`Level Select`) dan penyimpanan progres otomatis.
- **Rintangan & Ekspresi Karakter**:
  - **Wortel**: Tujuan akhir level — kelinci menampilkan ekspresi senang (`BunnyHappy`) sebelum popup kemenangan muncul.
  - **Kubangan Air**: Mengurangi 1 nyawa, kelinci menampilkan ekspresi bingung (`BunnyConfused`), kembali ke posisi awal, dan mereset susunan perintah.
  - **Lubang**: Menghabiskan seluruh nyawa dan menampilkan ekspresi sedih (`BunnySad`) sebelum popup gagal muncul.
- **Indikator Bintang & Nyawa**: HUD real-time untuk memantau bintang yang terkumpul (`0/3`) dan sisa nyawa (`3/3`).
- **Sistem Audio & Pengaturan**: Musik latar (`BGM`), efek suara (`SFX`), serta popup **Pause** dan **Pengaturan** dengan latar belakang blur.

## Cara Bermain
1. Pilih **Mulai Bermain** pada menu utama, lalu pilih level yang tersedia.
2. Klik tombol arah (**KIRI**, **ATAS**, **BAWAH**, **KANAN**) untuk mengisi slot pada panel **SUSUN PERINTAH**.
3. Klik salah satu slot jika ingin menghapus perintah tertentu, atau tekan **KOSONGKAN PERINTAH** untuk mengulang susunan.
4. Tekan **MULAI** untuk menjalankan perintah kelinci hingga mencapai wortel.

## Struktur Folder
```text
bunny-bites/
├── assets/        # Aset visual (karakter, environment, props, UI) & audio
├── scenes/        # Scene Godot (kelinci, level select, popup pause/settings/hasil)
├── scripts/       # Script pengelola game, audio, HUD, dan controller popup
├── shaders/       # Shader blur untuk latar belakang popup
├── arena.gd       # Logika grid permainan, pergerakan, rintangan, dan kondisi menang/kalah
├── main.tscn      # Scene gameplay utama
├── main_menu.tscn # Scene menu utama
└── project.godot  # Konfigurasi project Godot 4.7
```
