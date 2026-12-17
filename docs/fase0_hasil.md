# Hasil Fase 0: Verifikasi Baseline

Tanggal: 17 Desember 2026

Kode yang diuji: RTL, testbench, dan proyek Quartus dari commit `e8bb573`. Isi `src/`, `tb/*.sv`,
dan `fpga/` tidak berubah sampai commit `e2feab6`. Commit di antaranya hanya mengubah `Makefile`,
`.gitignore`, README, dan menambah `tb/batch.do`.

Ringkasan: keempat testbench lolos, dan kompilasi Quartus berhasil dengan timing 50 MHz terpenuhi.
Proyek ini hanya disimulasikan dan tidak diprogram ke board. Karena itu pin tidak di-assign dan
Quartus tidak membuat `.sof`. Kondisi ini memang diharapkan dan tidak perlu diperbaiki.
Perbandingan dengan tabel di `docs/PROGRESS.md` belum bisa dilakukan karena file itu belum ada
di repo.

## Lingkungan

| Komponen | Versi |
|---|---|
| OS dan shell | Windows, MSYS2 UCRT64 (8 prosesor) |
| Simulator | Questa Altera Starter FPGA Edition-64 2025.3 |
| Sintesis | Quartus Prime Pro 26.3.0 Build 114 |
| Python | 3.14 di laptop. Golden model dicek dengan Python 3.13 |
| GNU Make | Tidak terpasang. `make test` diganti perintah `vsim` langsung (lihat bawah) |

Lisensi Questa Starter bersifat *nodelocked* dan hanya mengizinkan satu sesi. Percobaan pertama
gagal dengan pesan *"an instance of QuestaSim is already running"*. Setelah Questa lain ditutup,
simulasi berjalan normal.

## Golden model

`python tb/golden_model.py`:

- 4 test vector resmi PRESENT-80 dan nilai cek CRC-32 (`CBF43926`) cocok.
- Ciphertext `KLMB=40%` dengan kunci `00112233445566778899` adalah `DA07A5E2770DB0A5`.
- `golden_pkg.sv` yang dibuat ulang identik dengan yang ada di repo (204 vektor, 14 frame).

## Simulasi Questa

Kompilasi `vlog` untuk 14 file selesai dengan `Errors: 0, Warnings: 0`. Simulasi selesai dengan kode
keluar 0.

| Testbench | Hasil |
|---|---|
| `tb_crc32` | PASS, 501 pemeriksaan |
| `tb_present_core` | PASS, 7060 pemeriksaan (latensi kunci 31 clock, blok 32 clock) |
| `tb_uart` | PASS, 516 pemeriksaan. Lebar 1 bit 8640 ns, ideal 8681 ns (−0,47 %) |
| `tb_slink_top` | PASS, 9 dari 9 skenario. Kesembilan state `frame_ctrl` terlewati. Waktu simulasi 23.142,6 µs |

Balasan 14 byte dari kesembilan skenario `tb_slink_top` sama persis dengan nilai di
`golden_pkg.sv`:

| No | Skenario | Balasan |
|---|---|---|
| 1 | Enkripsi sebelum kunci dimuat (E3) | `5AE300000000000000004E07C3D9` |
| 2 | Muat kunci `00112233445566778899` | `5A0000000000000000004DBC7EF7` |
| 3 | Enkripsi `KLMB=40%` | `5A00DA07A5E2770DB0A5B84ACCE6` |
| 4 | Dekripsi kembali ke `KLMB=40%` | `5A004B4C4D423D3430259E74225E` |
| 5 | Satu bit terbalik (E1) | `5AE1000000000000000060F1EB5F` |
| 6 | Perintah `07` tidak dikenal (E2) | `5AE20000000000000000597CD79A` |
| 7 | Reset di tengah frame, kunci hilang (E3) | `5AE300000000000000004E07C3D9` |
| 8 | Muat kunci `FF..FF` | `5A0000000000000000004DBC7EF7` |
| 9 | Test vector resmi `00..00` | `5A00E72C46C0F594504902B95214` |

## Kompilasi Quartus

Hasil `quartus_sh --flow compile slink_top`: *Full Compilation was successful*, 0 error, 7 warning,
waktu 1 menit 29 detik.

| Besaran | Nilai |
|---|---|
| Device | Cyclone 10 GX `10CX220YF780I5G` |
| Logika | 459 / 80.330 ALM (< 1 %) |
| Register | 538 |
| Pin | 7 / 340 |
| Memori, DSP, PLL, transceiver | 0 |
| Setup slack (Slow 900mV 100C) | +14,412 ns pada periode 20 ns |
| Hold slack (Fast 900mV −40C) | +0,020 ns |
| Minimum pulse width slack | +9,775 ns |
| Fmax | 178,95 MHz, target 50 MHz |

Sintesis juga mencatat bahwa 10 register kehilangan semua fanout dan dibuang. Ini hanya pesan Info.

| Warning | Arti | Tindakan |
|---|---|---|
| 25315, 15714, 12677 | Ketujuh pin belum punya lokasi, I/O standard, dan drive strength | Tidak perlu, tidak memakai board |
| 25196, 25207 | Karena itu assembler tidak membuat `.sof` | Tidak perlu, `.sof` hanya untuk memprogram board |
| 17951, 18655 | 12 kanal transceiver RX/TX tidak dipakai | Aman diabaikan |

Kompilasi menulis `fpga/qdb/`, `fpga/tmp-clearbox/`, dan `fpga/dni/`. Ketiganya sudah ada di
`.gitignore`. `slink_top.qsf` tidak diubah oleh Quartus.

## Belum selesai

- Perbandingan dengan tabel di `docs/PROGRESS.md`. File itu, `CLAUDE.md`, dan
  `docs/referensi/ketentuan_tugas_besar.pdf` belum ada di repo.

## Cara mengulang

Dari root repo, dengan `vsim` dan `quartus_sh` di `PATH`, dan tanpa sesi Questa lain yang terbuka:

```sh
(cd tb && vsim -c -l transcript.make -do batch.do < /dev/null); echo "kode keluar vsim: $?"
grep -E '\[(PASS|FAIL)\]|lebar 1 bit|\*\* (Error|Fatal)|Errors: [1-9]' tb/transcript.make
(cd fpga && quartus_sh --flow compile slink_top); echo "kode keluar quartus: $?"
cat fpga/output_files/slink_top.fit.summary
grep -A6 'Fmax Summary' fpga/output_files/slink_top.sta.rpt
```

Kalau GNU Make tersedia, `make test` menggantikan dua perintah pertama.
