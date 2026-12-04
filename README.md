# Lumma Stealer - Local IoC Pattern Check (Triage v2.0)

Skrip PowerShell defensif untuk melakukan pemindaian awal (*triage*) terhadap indikator kompromi (*Indicators of Compromise* / IoC) lokal yang umum terkait dengan aktivitas **Lumma Stealer** pada sistem operasi Windows.

## Fitur Pemindaian (v2.0)
1. **Validasi Sistem Operasi Otomatis:** Mencegah eksekusi di luar lingkungan Windows (Linux/macOS/Android) untuk menghindari *false positive*.
2. **Proses Aktif:** Mendeteksi proses yang berjalan dari direktori tidak wajar (`AppData` & `Temp`).
3. **Staging Folder/File:** Memindai arsip dan file eksekusi sementara baru (3 hari terakhir) di folder `Temp`.
4. **Registry Autostart:** Mengecek entri persistensi mencurigakan pada *Registry Run* (`HKCU` & `HKLM`).
5. **Scheduled Tasks:** Memeriksa tugas terjadwal aktif yang menjalankan perintah dari `AppData`, `Temp`, atau menggunakan parameter tersembunyi.
6. **Koneksi Jaringan Keluar:** Memantau koneksi TCP keluar (*Established*) yang diinisiasi oleh proses *scripting* atau *LOLBins* (`powershell`, `cmd`, `mshta`, `rundll32`, dll.).
7. **Ekspor Laporan Otomatis:** Menyimpan ringkasan temuan ke dalam file laporan teks (`Triage-Report-YYYYMMDD-HHMMSS.txt`) jika ditemukan indikator risiko.

## Prasyarat
* Sistem Operasi: **Windows 10 / Windows 11**.
* **Windows PowerShell 5.1** atau **PowerShell 7+**.

## Cara Penggunaan di Windows

1. **Unduh Skrip**
   Clone repositori ini ke komputer Windows Anda:
   ```powershell
   git clone https://github.com
   cd lumma-ioc-check
   ```

2. **Buka PowerShell sebagai Administrator**
   Klik kanan pada menu **Start**, lalu pilih **Terminal (Admin)** atau **Windows PowerShell (Admin)** agar skrip memiliki hak akses penuh membaca proses dan *Registry*.

3. **Izinkan Eksekusi Skrip (Jika Diblokir)**
   Jika muncul peringatan *Execution Policy*, jalankan perintah ini untuk sesi saat ini:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```

4. **Jalankan Skrip Pemindaian**
   ```powershell
   .\lumma-ioc-check.ps1
   ```

## Catatan Penting
* Alat ini berfungsi sebagai pemindai *triage* cepat dan bukan pengganti solusi EDR atau antivirus penuh.
* Jika ditemukan indikator berisiko tinggi, segera putuskan koneksi jaringan perangkat dan lakukan analisis forensik lebih lanjut.

## Repository
https://github.com/rafipecintadunia-android/lumma-ioc-check.git
