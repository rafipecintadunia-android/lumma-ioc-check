# lumma-ioc-check

Skrip pemeriksaan statis defensif (*read-only*) untuk mengidentifikasi indikator terkait artefak browser/ekstensi, pola deobfuskasi, serta indikator jaringan/API pada file teks, kode, atau log analisis.

## Modul di `MAIN/`
* `MAIN/deobfuscate_check.py` — Pemeriksaan statis pola deobfuskasi dan artefak browser
* `MAIN/extension_ioc_check.py` — Pemeriksaan statis indikator ID ekstensi dan jalur artefak browser
* `MAIN/c2_ioc_check.py` — Pemeriksaan statis indikator jaringan, fungsi, resolver API, dan parameter
* `MAIN/ioc_scanner.py` — Runner terpadu yang menjalankan pemeriksa di `MAIN/` dan mencetak ringkasan JSON

## Penggunaan
```bash
python3 MAIN/ioc_scanner.py .

