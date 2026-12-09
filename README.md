# Kost Simulator Life
Unity 3D (URP), kamera ala SimCity, karakter anime/kartun.

## Cara mulai
1. Unity Hub -> New project -> **3D (URP)** (Unity 6 disarankan). Tutup Unity.
2. Salin isi folder ini (`Assets/`, `.github/`, `.gitignore`, `updates/`) ke project tersebut.
3. Buka project, buat scene `MainMenu` dan `Game`, masukkan keduanya ke Build Settings.
4. Push ke GitHub. Tambah Secrets: `UNITY_LICENSE`, `UNITY_EMAIL`, `UNITY_PASSWORD` (lihat docs game.ci).
5. Update berikutnya: upload ZIP ke folder `updates/` -> otomatis diekstrak menimpa repo -> build jalan.

Data pemain ada di `persistentDataPath`, jadi tidak hilang saat update; login tersimpan lewat sesi.
