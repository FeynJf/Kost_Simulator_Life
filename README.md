# Kost Simulator Life (Godot 4.3, offline)

Game simulasi kost 3D bergaya anime/kartun. Tanpa lisensi, tanpa akun, tanpa internet.

## Isi game
- Login lokal (username+password), sesi tersimpan: tidak perlu login ulang, data aman saat update
- Buat kost sendiri: beri nama -> rumah kecil otomatis -> upgrade (Rp1.000.000 untuk level 2, dst) -> perluas tanah / perluas rumah
- Kamera ala SimCity (geser, zoom, putar), karakter anime berekspresi (senang, marah, sedih, kaget)
- HP: App Store, Shop (dekorasi dalam/luar), Internet (XL One, Indihome, NetKing, SuperNetwork, Starlite; teknisi datang), Toktok, Kost Apply (harga harian/mingguan/bulanan, data kost, pesan penghuni)
- Penghuni datang otomatis, bayar sewa, menilai kost dan mengirim saran lewat chat
- Mampir ke kost teman dan Co-op: menyusul (butuh server online)

## Membuat APK lewat GitHub
1. Upload **seluruh isi ZIP** ke root repo (file `project.godot`, folder `scripts`, `.github`, dll harus ada di root).
2. Buka tab **Actions** -> **Build APK (Godot)** -> **Run workflow** (atau cukup push ke `main`).
3. APK ada di tab **Releases** (prerelease) dan di Artifacts. Unduh, lalu pasang di HP (izinkan "instal dari sumber tidak dikenal").

## Update lewat ZIP
Upload ZIP berisi file yang berubah ke folder `updates/` -> otomatis diekstrak menimpa repo -> build APK jalan.

## Mencoba di komputer
Buka folder ini dengan Godot 4.3 dan tekan Play.

## Catatan
- Game berjalan landscape (layar melebar). Font: Fredoka (lisensi SIL OFL).
- Tes otomatis: `godot --headless --path . res://tests/test.tscn`
