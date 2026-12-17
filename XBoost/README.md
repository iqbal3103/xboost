# XBoost (iPhone X • iOS 15/16 Rootless / Dopamine)

Tweak ringan untuk membuat iPhone X terasa lebih responsif dan mengurangi freeze/stutter di SpringBoard tanpa membebani aplikasi lain.

## Fitur Utama
1. **Percepat Animasi Sistem (SpringBoard & Fluid Gestures)**
   - Mempercepat animasi `SBFFluidBehaviorSettings` (buka/tutup aplikasi, App Switcher, Control Center, Folder) dan transisi `UIView` SpringBoard.
   - Default skala kecepatan: `0.40` (bisa diatur `0.15` – `1.0` di Settings).
2. **Kurangi Blur & Transparansi Berat (Ringankan GPU A11)**
   - Mengaktifkan mode pengurangan transparansi khusus di SpringBoard (`UIAccessibilityIsReduceTransparencyEnabled`) agar Dock, Folder, Control Center, dan Notification Center tidak melakukan Gaussian blur berat secara terus-menerus.
   - Menurunkan resolusi render `CABackdropLayer` yang tersisa (`scale 0.25`) dan menonaktifkan efek *parallax* (`addMotionEffect:`).
3. **Menu Pengaturan di Settings (`XBoost`)**
   - Toggle aktif/nonaktif setiap fitur, slider kecepatan animasi, tombol **Respring Sekarang**, **Cek Status RAM Perangkat**, dan **Reset ke Pengaturan Awal**.
4. **Aman dari Konflik Aplikasi**
   - Filter hanya menargetkan `com.apple.springboard`, sehingga tidak menyentuh aplikasi perbankan, game, atau app App Store.

## Cara Build `.deb` via GitHub Actions
1. Buat repository baru di GitHub (misalnya `XBoost`).
2. Upload seluruh isi folder `XBoost` ini ke branch `main` (termasuk folder tersembunyi `.github/workflows/build.yml`).
3. Buka tab **Actions** di GitHub repository Anda, pilih workflow **Build XBoost Rootless DEB** (berjalan otomatis saat push, atau klik **Run workflow**).
4. Setelah selesai (centang hijau), scroll ke bawah di halaman workflow run dan unduh **Artifacts -> `XBoost-rootless-deb`**.
5. Ekstrak file `.zip` untuk mendapatkan file `.deb` (`com.iqbal.xboost_1.0.0_iphoneos-arm64.deb`).

## Cara Install di iPhone X (Dopamine)
1. Kirim file `.deb` ke iPhone X (AirDrop, iCloud Drive, atau Telegram/WhatsApp ke Files).
2. Buka file `.deb` di aplikasi **Files**, pilih **Share -> Sileo** (atau **Zebra**).
3. Tekan **Get / Install** lalu **Respring**.
4. Buka **Settings -> XBoost** untuk mengatur kecepatan sesuai selera.

## Catatan Penting Soal Freeze di iPhone X
Tweak ini membantu meringankan beban animasi & GPU SpringBoard, namun freeze pada iPhone X (RAM 3 GB) juga sering disebabkan oleh:
- **Terlalu banyak tweak lain** yang ter-inject ke semua aplikasi (`com.apple.UIKit`).
- **RAM hampir penuh** (bisa dicek lewat tombol *Cek Status RAM Perangkat* di Settings -> XBoost).
- **Kesehatan baterai di bawah 80%** (*Peak Performance Capability* menurunkan kecepatan CPU A11 saat baterai drop).
