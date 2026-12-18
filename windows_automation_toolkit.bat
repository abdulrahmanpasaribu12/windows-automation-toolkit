@echo off
title Windows Automation Toolkit - All-in-One
color 0F

:: ============================================================================
::   WINDOWS AUTOMATION TOOLKIT (ALL-IN-ONE)
::   Modul  : Cleanup Cache | Network Tool | Backup Lokal | Post-Install Winget
::   Catatan: Klik kanan -> "Run as administrator" untuk fitur sistem & jaringan
:: ============================================================================

:MENU_UTAMA
cls
echo ====================================================================
echo            WINDOWS AUTOMATION TOOLKIT (ALL-IN-ONE)
echo ====================================================================
echo.
echo   [1] Pembersihan Cache ^& File Sampah   (Butuh Admin)
echo   [2] Konfigurasi ^& Reset Jaringan      (Butuh Admin)
echo   [3] Backup Data Lokal Otomatis        (Robocopy)
echo   [4] Otomasi Pasca-Instal Windows      (WIB + Winget, Butuh Admin)
echo.
echo   [0] Keluar
echo.
echo ====================================================================
set "pilihan="
set /p "pilihan=Pilih modul [0-4]: "

if "%pilihan%"=="1" goto MODUL_CLEANUP
if "%pilihan%"=="2" goto MODUL_NETWORK
if "%pilihan%"=="3" goto MODUL_BACKUP
if "%pilihan%"=="4" goto MODUL_POSTINSTALL
if "%pilihan%"=="0" exit /b
goto MENU_UTAMA


:: ============================================================================
::   HELPER: CEK HAK AKSES ADMINISTRATOR
:: ============================================================================
:CEK_ADMIN
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo [PERINGATAN] Modul ini memerlukan hak akses Administrator.
    echo Tutup jendela ini, klik kanan file .bat, lalu pilih "Run as administrator".
    echo.
    pause
    exit /b 1
)
exit /b 0


:: ============================================================================
::   MODUL 1: PEMBERSIHAN CACHE & FILE SEMENTARA
:: ============================================================================
:MODUL_CLEANUP
cls
color 0A
call :CEK_ADMIN
if %errorLevel% neq 0 ( color 0F & goto MENU_UTAMA )

echo ====================================================================
echo               [1] PEMBERSIHAN CACHE ^& FILE SEMENTARA
echo ====================================================================
echo.

echo [1/4] Membersihkan folder Temp pengguna...
del /s /f /q "%TEMP%\*.*" >nul 2>&1
for /d %%x in ("%TEMP%\*") do rd /s /q "%%x" >nul 2>&1

echo [2/4] Membersihkan folder Windows Temp...
del /s /f /q "C:\Windows\Temp\*.*" >nul 2>&1
for /d %%x in ("C:\Windows\Temp\*") do rd /s /q "%%x" >nul 2>&1

echo [3/4] Membersihkan Prefetch ^& Recycle Bin...
del /s /f /q "C:\Windows\Prefetch\*.*" >nul 2>&1
PowerShell.exe -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1

echo [4/4] Membersihkan cache DNS...
ipconfig /flushdns >nul 2>&1

echo.
echo [SELESAI] Cache dan file sementara berhasil dibersihkan.
pause
color 0F
goto MENU_UTAMA


:: ============================================================================
::   MODUL 2: NETWORK QUICK TOOL
:: ============================================================================
:MODUL_NETWORK
cls
color 0B
call :CEK_ADMIN
if %errorLevel% neq 0 ( color 0F & goto MENU_UTAMA )

:SUBMENU_NETWORK
cls
echo ====================================================================
echo                  [2] NETWORK QUICK TOOL (WINDOWS)
echo ====================================================================
echo.
echo   [1] Cek Informasi IP ^& Koneksi Lengkap
echo   [2] Flush DNS ^& Release/Renew IP
echo   [3] Reset Total Jaringan (Winsock + TCP/IP)
echo   [4] Set DNS Cepat (Cloudflare 1.1.1.1 / Google 8.8.8.8)
echo   [5] Kembalikan DNS ke Otomatis (DHCP)
echo.
echo   [0] Kembali ke Menu Utama
echo.
echo ====================================================================
set "net_choice="
set /p "net_choice=Pilih menu jaringan [0-5]: "

if "%net_choice%"=="1" goto NET_INFO
if "%net_choice%"=="2" goto NET_FLUSH
if "%net_choice%"=="3" goto NET_RESET
if "%net_choice%"=="4" goto NET_SETDNS
if "%net_choice%"=="5" goto NET_DHCPDNS
if "%net_choice%"=="0" ( color 0F & goto MENU_UTAMA )
goto SUBMENU_NETWORK

:NET_INFO
cls
ipconfig /all
echo.
pause
goto SUBMENU_NETWORK

:NET_FLUSH
cls
echo Menjalankan Flush DNS ^& Release/Renew IP...
ipconfig /flushdns
ipconfig /release
ipconfig /renew
echo.
echo [SELESAI]
pause
goto SUBMENU_NETWORK

:NET_RESET
cls
echo Mereset Winsock dan TCP/IP stack...
netsh winsock reset
netsh int ip reset
ipconfig /flushdns
echo.
echo [INFO] Silakan restart komputer agar perubahan diterapkan sepenuhnya.
pause
goto SUBMENU_NETWORK

:NET_SETDNS
cls
echo Daftar interface jaringan saat ini:
echo --------------------------------------------------------------------
netsh interface show interface
echo --------------------------------------------------------------------
echo.
set "iface="
set /p "iface=Ketik nama interface persis (misal: Wi-Fi atau Ethernet): "
if "%iface%"=="" goto SUBMENU_NETWORK
netsh interface ip set dns name="%iface%" static 1.1.1.1 primary
netsh interface ip add dns name="%iface%" 8.8.8.8 index=2
ipconfig /flushdns
echo.
echo [SELESAI] DNS pada "%iface%" diatur ke 1.1.1.1 / 8.8.8.8
pause
goto SUBMENU_NETWORK

:NET_DHCPDNS
cls
echo Daftar interface jaringan saat ini:
echo --------------------------------------------------------------------
netsh interface show interface
echo --------------------------------------------------------------------
echo.
set "iface="
set /p "iface=Ketik nama interface persis (misal: Wi-Fi atau Ethernet): "
if "%iface%"=="" goto SUBMENU_NETWORK
netsh interface ip set dns name="%iface%" dhcp
ipconfig /flushdns
echo.
echo [SELESAI] DNS pada "%iface%" dikembalikan ke otomatis (DHCP).
pause
goto SUBMENU_NETWORK


:: ============================================================================
::   MODUL 3: BACKUP DATA LOKAL (ROBOCOPY)
:: ============================================================================
:MODUL_BACKUP
cls
color 0E

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set "TODAY=%%i"

echo ====================================================================
echo                 [3] BACKUP DATA LOKAL (ROBOCOPY)
echo ====================================================================
echo.
set "SRC="
set "DST="
set /p "SRC=Masukkan folder SUMBER (contoh: D:\DataKerja): "
set /p "DST=Masukkan folder TUJUAN (contoh: E:\Backup): "

if not exist "%SRC%" (
    echo.
    echo [ERROR] Folder sumber tidak ditemukan: "%SRC%"
    pause
    color 0F
    goto MENU_UTAMA
)

if "%DST%"=="" (
    echo.
    echo [ERROR] Folder tujuan tidak boleh kosong.
    pause
    color 0F
    goto MENU_UTAMA
)

set "TARGET=%DST%\Backup_%TODAY%"
echo.
echo Memulai proses backup:
echo   Sumber : "%SRC%"
echo   Tujuan : "%TARGET%"
echo.

robocopy "%SRC%" "%TARGET%" /E /Z /R:2 /W:3 /XJ /NP

echo.
echo [SELESAI] Backup tersimpan di "%TARGET%"
pause
color 0F
goto MENU_UTAMA


:: ============================================================================
::   MODUL 4: OTOMASI PASCA-INSTAL WINDOWS (WIB & WINGET)
:: ============================================================================
:MODUL_POSTINSTALL
cls
color 0D
call :CEK_ADMIN
if %errorLevel% neq 0 ( color 0F & goto MENU_UTAMA )

echo ====================================================================
echo             [4] OTOMASI PASCA-INSTAL WINDOWS (WINGET)
echo ====================================================================
echo.

where winget >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Winget tidak ditemukan. Pastikan App Installer sudah terpasang.
    pause
    color 0F
    goto MENU_UTAMA
)

echo [1/3] Menyetel zona waktu ke WIB (SE Asia Standard Time)...
tzutil /s "SE Asia Standard Time"
w32tm /resync >nul 2>&1

echo [2/3] Menginstal aplikasi esensial via Winget...
winget install --id 7zip.7zip -e --silent --accept-package-agreements --accept-source-agreements
winget install --id Google.Chrome -e --silent --accept-package-agreements --accept-source-agreements
winget install --id VideoLAN.VLC -e --silent --accept-package-agreements --accept-source-agreements
winget install --id PDF24.PDF24Creator -e --silent --accept-package-agreements --accept-source-agreements
winget install --id Notepad++.Notepad++ -e --silent --accept-package-agreements --accept-source-agreements

echo [3/3] Membersihkan cache DNS...
ipconfig /flushdns >nul 2>&1

echo.
echo [SELESAI] Pengaturan zona waktu dan aplikasi dasar telah diterapkan.
pause
color 0F
goto MENU_UTAMA
