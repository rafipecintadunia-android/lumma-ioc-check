# Lumma Stealer - Local IoC Pattern Check (Triage)

Skrip PowerShell ringan untuk melakukan pemindaian awal (*triage*) terhadap indikator kompromi (*Indicators of Compromise* / IoC) lokal yang umum terkait dengan malware **Lumma Stealer** pada sistem operasi Windows.

## Fitur Pemindaian
1. **Proses Aktif:** Mendeteksi proses yang berjalan dari direktori tidak wajar (`AppData` & `Temp`).
2. **Staging Folder/File:** Memeriksa keberadaan folder atau file sementara yang mencurigakan.
3. **Registry Autostart:** Mengecek entri persistensi pada *Registry Run*.
4. **Koneksi Jaringan:** Memantau koneksi TCP keluar (*Established*) yang sedang aktif.

## Prasyarat
* Sistem Operasi: **Windows 10 / Windows 11** (Tidak didukung di Linux/macOS/Android).
* **Windows PowerShell 5.1** atau **PowerShell 7+**.

## Cara Penggunaan di Windows

1. **Unduh Skrip**
   Clone repositori ini atau unduh file `lumma-ioc-check.ps1` ke komputer Windows Anda:
   ```powershell
   git clone https://github.com
   cd lumma-ioc-check
   ```

2. **Buka PowerShell sebagai Administrator**
   Klik kanan pada menu **Start**, lalu pilih **Terminal (Admin)** atau **Windows PowerShell (Admin)** agar skrip memiliki izin penuh membaca proses dan *Registry*.

3. **Izinkan Eksekusi Skrip (Jika Diblokir)**
   Jika muncul error *Execution Policy*, jalankan perintah ini untuk mengizinkan skrip berjalan pada sesi saat ini:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```

4. **Jalankan Skrip Pemindaian**
   ```powershell
   .\lumma-ioc-check.ps1
   ```

## Catatan Penting
* Skrip ini merupakan alat bantu *triage* cepat dan bukan pengganti antivirus penuh.
* Jika ditemukan indikator berisiko tinggi, segera putuskan koneksi internet perangkat dan lakukan analisis forensik lebih lanjut.
