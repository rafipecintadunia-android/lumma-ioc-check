# lumma-ioc-check

Skrip pemeriksaan statis defensif (*read-only*) untuk mendeteksi indikator terkait artefak browser/ekstensi, pola deobfuskasi, informasi sistem, alur pengumpulan/eksfiltrasi, deklarasi header/NT, serta indikator jaringan/API pada file teks, kode, atau log analisis.

## Modul di `MAIN/`
* `MAIN/deobfuscate_check.py` — Pemeriksaan statis pola deobfuskasi dan artefak browser
* `MAIN/extension_ioc_check.py` — Pemeriksaan statis indikator ID ekstensi dan jalur artefak browser
* `MAIN/c2_ioc_check.py` — Pemeriksaan statis indikator jaringan, fungsi, resolver API, dan parameter
* `MAIN/sysinfo_ioc_check.py` — Pemeriksaan statis indikator pengumpulan informasi sistem
* `MAIN/exfil_ioc_check.py` — Pemeriksaan statis indikator rutinitas traversal, profil browser/wallet, dan eksfiltrasi
* `MAIN/header_ioc_check.py` — Pemeriksaan statis deklarasi fungsi header, konversi *wide-char*, dan atribut berkas NT
* `MAIN/ioc_scanner.py` — Runner terpadu yang menjalankan pemeriksa di `MAIN/` dan mencetak ringkasan JSON

## Penggunaan
```bash
python3 MAIN/ioc_scanner.py . --exclude-self

https://github.com/rafipecintadunia-android/lumma-ioc-check.git
