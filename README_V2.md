# Windows Automation Toolkit (All-in-One v2.0)

Satu file skrip Batch (`windows_automation_toolkit.bat`) ringan untuk mempercepat perawatan Windows, konfigurasi jaringan, backup data lokal, setup awal pasca-instal, dan perbaikan sistem—tanpa perlu mengunduh banyak file terpisah.

## Fitur Utama

| Menu | Modul | Fungsi | Butuh Admin? |
| :---: | :--- | :--- | :---: |
| `[1]` | **Cleanup Cache** | Membersihkan Temp pengguna, Windows Temp, Prefetch, Recycle Bin, dan cache DNS | Ya |
| `[2]` | **Network Quick Tool** | Cek IP lengkap, Flush DNS & Renew IP, Reset Winsock/TCP-IP, set DNS (Cloudflare/Google), dan kembalikan ke DHCP | Ya |
| `[3]` | **Backup Lokal** | Menyalin folder otomatis ke subfolder bertanggal (`Backup_YYYY-MM-DD`) menggunakan `robocopy` | Tidak |
| `[4]` | **Post-Install Windows** | Menyetel zona waktu WIB (`SE Asia Standard Time`) dan menginstal aplikasi esensial via `winget` (7-Zip, Chrome, VLC, PDF24 Creator, Notepad++) | Ya |
| `[5]` | **Perbaikan Sistem Windows** | Submenu perbaikan berisi **SFC & DISM otomatis**, **Reset Windows Update** (bersihkan cache `SoftwareDistribution\Download`), dan **Perbaikan Icon Cache & restart File Explorer** | Ya |

## Cara Penggunaan

1. Unduh file **`windows_automation_toolkit.bat`** dari repositori ini.
2. Klik kanan file tersebut lalu pilih **Run as administrator** (wajib untuk modul `[1]`, `[2]`, `[4]`, dan `[5]`; untuk modul backup `[3]` bisa dijalankan normal).
3. Pilih nomor menu yang diinginkan dan ikuti petunjuk di layar.

## Persyaratan & Catatan

- **Sistem Operasi:** Windows 10 / 11.
- **Koneksi Internet:** Diperlukan saat menjalankan modul `[4]` (Winget) dan disarankan aktif saat menjalankan **DISM** pada modul `[5]`.
- **Kustomisasi Aplikasi:** Daftar aplikasi pada modul `[4]` dapat diubah langsung dengan mengedit bagian `winget install --id ...` (cari ID paket lewat `winget search [nama-aplikasi]`).
- **Catatan Reset Windows Update:** Opsi ini hanya menghapus isi folder `SoftwareDistribution\Download`, sehingga riwayat pembaruan yang sudah terpasang tetap aman.

## Keamanan

Skrip ini tidak menyimpan kata sandi, token, maupun konfigurasi jaringan privat, sehingga aman dijalankan secara lokal maupun dibagikan di repositori publik.
