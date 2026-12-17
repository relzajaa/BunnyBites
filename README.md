# Bunny Bites

**Bunny Bites** adalah game edukasi puzzle yang melatih logika algoritma, dibuat dengan **Godot Engine 4.7**. Pemain menuntun seekor kelinci dengan menyusun urutan perintah langkah demi langkah, menghindari rintangan, mengumpulkan bintang, dan mencapai wortel.

## Tujuan Permainan
Pemain diajak berpikir runtut: merencanakan seluruh langkah terlebih dahulu, menjalankannya, lalu memperbaiki susunan jika masih keliru.

## Cara Bermain
1. Pilih **Mulai Bermain** pada menu utama, lalu pilih level.
2. Klik tombol arah (**Kiri, Atas, Kanan, Bawah**) untuk mengisi panel **Susun Perintah**, maksimal 7 langkah.
3. Klik salah satu slot untuk menghapus perintah, atau tekan **Kosongkan Perintah** untuk mengulang.
4. Tekan **Mulai** untuk menjalankan perintah.
5. Kumpulkan hingga 3 bintang dan capai wortel.

## Rintangan dan Nyawa
Pemain memiliki 3 nyawa di setiap level.

| Objek | Efek | Ekspresi kelinci |
|---|---|---|
| Kubangan air | Nyawa berkurang 1, kelinci kembali ke awal, dan perintah direset | Bingung |
| Lubang | Semua nyawa habis dan level gagal | Sedih |
| Wortel | Level selesai | Senang |

## Fitur
- 3 level yang terbuka secara bertahap
- Penyimpanan otomatis untuk progres level dan bintang terbaik
- Indikator nyawa dan bintang di layar
- Musik latar dan efek suara yang dapat diaktifkan atau dimatikan
- Menu jeda dan pengaturan

## Cara Menjalankan
1. Unduh atau *clone* repositori ini.
2. Buka Godot 4.7, pilih **Import**, lalu pilih `bunny-bites/project.godot`.
3. Tekan **F5** untuk memainkan game.

## Struktur Folder
```text
bunny-bites/
├── assets/        # Gambar dan audio
├── scenes/        # Scene kelinci, pilih level, dan popup
├── scripts/       # Pengelola game, audio, dan HUD
├── shaders/       # Efek blur latar popup
├── arena.gd       # Logika grid, gerakan, dan rintangan
├── main.tscn      # Scene permainan
├── main_menu.tscn # Scene menu utama
└── project.godot  # Konfigurasi proyek
```

---
<p align="center">© 2026 Dibuat oleh <b>Kelompok 2C</b></p>