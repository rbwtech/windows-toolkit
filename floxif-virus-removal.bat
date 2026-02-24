@echo off
title Pembersih Virus Floxif (Versi Perbaikan)
color 0A
echo ======================================================
echo          SCRIPT PEMBERSIHAN VIRUS FLOXIF
echo ======================================================
echo.
echo Script ini akan membersihkan virus Floxif dari sistem Anda.
echo PERINGATAN: Script ini harus dijalankan sebagai Administrator!
echo.
echo Tekan tombol apa saja untuk melanjutkan...
pause >nul

:: Verifikasi akses administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Script ini memerlukan hak Administrator.
    echo Silakan klik kanan pada file batch dan pilih "Run as administrator"
    echo.
    pause
    exit
)

echo.
echo [INFO] Mulai proses pembersihan...
echo.

:: Matikan proses yang mungkin terkait
echo [PROSES] Menghentikan proses yang mencurigakan...
taskkill /f /im conres.dll >nul 2>&1
taskkill /f /im symsrv.dll >nul 2>&1
taskkill /f /im cores.dll >nul 2>&1
taskkill /f /im msrv.dll >nul 2>&1
taskkill /f /im ffff.dll >nul 2>&1
echo [SELESAI] Proses dihentikan.
echo.

:: Hapus file virus satu per satu dengan feedback
echo [PROSES] Menghapus file malware...

echo   * Mencoba menghapus symsrv.dll...
if exist "%ProgramFiles%\Common Files\System\symsrv.dll" (
    del /f /q "%ProgramFiles%\Common Files\System\symsrv.dll" >nul 2>&1
    if exist "%ProgramFiles%\Common Files\System\symsrv.dll" (
        echo     - Gagal menghapus file (mungkin sedang digunakan)
    ) else (
        echo     - File berhasil dihapus
    )
) else (
    echo     - File tidak ditemukan
)

echo   * Mencoba menghapus cores.dll...
if exist "%ProgramFiles%\Common Files\System\cores.dll" (
    del /f /q "%ProgramFiles%\Common Files\System\cores.dll" >nul 2>&1
    if exist "%ProgramFiles%\Common Files\System\cores.dll" (
        echo     - Gagal menghapus file (mungkin sedang digunakan)
    ) else (
        echo     - File berhasil dihapus
    )
) else (
    echo     - File tidak ditemukan
)

echo   * Mencoba menghapus msrv.dll...
if exist "%ProgramFiles%\Common Files\System\msrv.dll" (
    del /f /q "%ProgramFiles%\Common Files\System\msrv.dll" >nul 2>&1
    if exist "%ProgramFiles%\Common Files\System\msrv.dll" (
        echo     - Gagal menghapus file (mungkin sedang digunakan)
    ) else (
        echo     - File berhasil dihapus
    )
) else (
    echo     - File tidak ditemukan
)

echo   * Mencoba menghapus ffff.dll...
if exist "%ProgramFiles%\Common Files\System\ffff.dll" (
    del /f /q "%ProgramFiles%\Common Files\System\ffff.dll" >nul 2>&1
    if exist "%ProgramFiles%\Common Files\System\ffff.dll" (
        echo     - Gagal menghapus file (mungkin sedang digunakan)
    ) else (
        echo     - File berhasil dihapus
    )
) else (
    echo     - File tidak ditemukan
)

echo   * Mencoba menghapus conres.dll dari folder temp pengguna...
del /f /q "%TEMP%\conres.dll" >nul 2>&1
del /f /q "%SystemRoot%\Temp\conres.dll" >nul 2>&1

:: Pengecekan pengguna yang ada (metode yang lebih aman)
echo   * Memeriksa direktori pengguna untuk file berbahaya...
for /d %%u in ("%SystemDrive%\Users\*") do (
    if exist "%%u\AppData\Local\Temp\conres.dll" (
        echo     - Mencoba menghapus conres.dll di %%u...
        del /f /q "%%u\AppData\Local\Temp\conres.dll" >nul 2>&1
    )
)

echo [SELESAI] File malware dihapus.
echo.

:: Bersihkan registry
echo [PROSES] Membersihkan registry yang terinfeksi...

:: Ekspor registry terlebih dahulu untuk backup
echo   * Mem-backup registry...
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows" "%TEMP%\windows_backup.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Windows" "%TEMP%\windows_wow_backup.reg" /y >nul 2>&1

:: Hapus kunci AppInit_DLLs yang mencurigakan
echo   * Menghapus entri AppInit_DLLs...
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows" /v AppInit_DLLs /f >nul 2>&1
reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Windows" /v AppInit_DLLs /f >nul 2>&1

:: Buat ulang kunci dengan nilai kosong untuk mencegah virus menambahkannya kembali
echo   * Membuat ulang entri dengan nilai kosong...
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows" /v AppInit_DLLs /t REG_SZ /d "" /f >nul 2>&1
reg add "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Windows" /v AppInit_DLLs /t REG_SZ /d "" /f >nul 2>&1

echo [SELESAI] Registry dibersihkan.
echo.

:: Bersihkan direktori startup Windows 
echo [PROSES] Membersihkan direktori startup...
echo   * Memeriksa file DLL di folder startup...
del /f /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\*.dll" >nul 2>&1
del /f /q "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Startup\*.dll" >nul 2>&1
echo [SELESAI] Direktori startup dibersihkan.
echo.

:: Bersihkan file temporary (dengan batas waktu untuk mencegah script terhenti)
echo [PROSES] Membersihkan file sementara...
echo   * Ini mungkin membutuhkan waktu, harap sabar...
:: Gunakan timeout untuk mencegah proses terlalu lama
start /b cmd /c "del /f /s /q "%TEMP%\*.*" >nul 2>&1"
timeout /t 5 /nobreak >nul
start /b cmd /c "del /f /s /q "%SystemRoot%\Temp\*.*" >nul 2>&1"
timeout /t 5 /nobreak >nul
echo [SELESAI] Pembersihan file sementara diproses di latar belakang.
echo.

:: Kosongkan Recycle Bin (dengan opsi untuk melewati jika terlalu lama)
echo [PROSES] Mengosongkan Recycle Bin...
echo   * Ini mungkin membutuhkan waktu, harap sabar...
start /b cmd /c "rd /s /q %SystemDrive%\$Recycle.bin >nul 2>&1"
timeout /t 3 /nobreak >nul
echo [SELESAI] Pengosongan Recycle Bin diproses di latar belakang.
echo.

:: Periksa drive lain (hanya yang terpasang aktif)
echo [PROSES] Memeriksa drive lain untuk file berbahaya...
for %%D in (C D E F) do (
    if exist %%D:\ (
        echo   * Memeriksa drive %%D:...
        if exist "%%D:\Program Files\Common Files\System\symsrv.dll" (
            del /f /q "%%D:\Program Files\Common Files\System\symsrv.dll" >nul 2>&1
            echo     - Mencoba menghapus symsrv.dll
        )
        if exist "%%D:\Program Files\Common Files\System\cores.dll" (
            del /f /q "%%D:\Program Files\Common Files\System\cores.dll" >nul 2>&1
            echo     - Mencoba menghapus cores.dll
        )
    )
)
echo [SELESAI] Pemeriksaan drive lain selesai.
echo.

echo ======================================================
echo          PEMBERSIHAN VIRUS FLOXIF SELESAI
echo ======================================================
echo.
echo LANGKAH SELANJUTNYA YANG HARUS DILAKUKAN:
echo 1. Boot ke Safe Mode dan jalankan Malwarebytes untuk scan penuh
echo 2. Pastikan antivirus Anda terupdate
echo 3. Hindari penggunaan CCleaner versi 5.33.6162 dan 1.07.3191
echo 4. Jika masalah masih berlanjut, gunakan alat Process Hacker untuk
echo    mengidentifikasi dan menghentikan proses berbahaya
echo.
echo Script ini telah menjalankan pembersihan dasar.
echo Beberapa proses seperti pengosongan temporary files dan Recycle Bin
echo mungkin masih berjalan di latar belakang.
echo.
echo Tekan tombol apa saja untuk keluar...
pause >nul