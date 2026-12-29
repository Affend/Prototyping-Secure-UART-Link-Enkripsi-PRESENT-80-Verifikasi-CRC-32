# Demo di DESim

Folder ini adalah proyek [DESim](https://github.com/fpgacademy/DESim), emulator papan DE1-SoC yang
menjalankan RTL di Questa dan menampilkan saklar, tombol, LED, dan 7-segmen di layar. Dengan ini
`slink_top` bisa didemokan langsung tanpa papan FPGA.

![DESim menampilkan 6 digit pertama ciphertext](../../docs/diagrams/desim_enkripsi.png)

| File | Isi |
|---|---|
| `top.sv` | Wrapper papan: sinkronisasi reset dan tombol, LED, dekoder 7-segmen |
| `demo_host.sv` | Pengganti laptop: menyusun frame, menghitung CRC, mengirim dan menerima lewat UART |
| `tb/tb.v` | Penghubung ke GUI, dari demo DESim (MIT, lihat `tb/LICENSE-DESim`) |
| `tb/tb_cek.sv` | Pemeriksaan otomatis 12 langkah tanpa GUI |
| `sim/` | Skrip yang dipanggil DESim, dan `cek.do` |

`slink_top` dipakai langsung dari `../../src/` tanpa perubahan. Ia hanya terhubung ke `demo_host`
lewat dua kabel UART, sama seperti ke laptop sungguhan. Papan DE1-SoC sudah menyediakan clock
50 MHz, jadi wrapper tidak memerlukan PLL.

## Persiapan (sekali saja)

1. Unduh `DESim.zip` dari bagian DESim di <https://www.fpgacademy.org/tools.html>, lalu ekstrak ke
   folder tanpa spasi, misalnya `C:\DESim`.
2. Buka `C:\DESim\DESim_run.bat` dengan Notepad dan ganti simulatornya ke Questa:

   ```bat
   REM set DESimulator=modelsim
   set DESimulator=questa
   ```

3. Bila `vsim` belum ada di `PATH` Windows, beri `REM` di depan baris `start java\bin\javaw.exe ...`
   yang aktif, lalu pakai baris ini (sesuaikan folder Questa):

   ```bat
   start java\bin\javaw.exe -m DESim/GUI.Main --simulator-path=C:\altera_pro\26.3\questa_fse\win64
   ```

## Menjalankan

1. Tutup semua jendela Questa. Lisensi Questa Starter hanya mengizinkan satu sesi.
2. Klik dua kali `DESim_run.bat`.
3. **Open Project**, pilih folder `fpga/desim` (bukan folder `sim` di dalamnya).
4. **Compile Testbench**, tunggu `Compilation successful` dan pastikan tidak ada baris merah.
5. **Start Simulation**, tunggu `Connected to the simulator`. 7-segmen menampilkan `--  --`.

Tombol di DESim berupa kotak centang. Tercentang berarti dilepas, jadi **menekan tombol = klik dua
kali**: hilangkan centangnya, lalu centang lagi. Frame terkirim saat centangnya dihilangkan.

SW0 dan KEY0 sama-sama berlabel 0. SW0 ada di baris **Switches** dan memilih perintah, sedangkan KEY0
ada di baris **Push Buttons** dan menghapus kunci. Tombol **Reset Signals** milik DESim hanya
mengembalikan tampilan; untuk mereset rangkaian, tekan KEY0.

| Kendali | Fungsi |
|---|---|
| KEY0 | Reset. Kunci di dalam chip ikut terhapus |
| KEY1 | Kirim satu frame |
| SW2..SW0 | Perintah: `001` enkripsi, `010` dekripsi hasil enkripsi terakhir, `011` muat kunci, lainnya tidak dikenal |
| SW3 | 0 = kunci `00112233445566778899` dan data `KLMB=40%`; 1 = test vector resmi (kunci `FF..FF`, data `00..00`) |
| SW4 | 1 = rusak satu bit frame di jalan |
| SW5 | 1 = data `KLMB=50%`, beda satu bit dari `KLMB=40%` |
| SW9..SW8 | Halaman 7-segmen: `00` perintah dan status, `01` sampai `11` isi balasan |

| LED | Menyala bila |
|---|---|
| LEDR0 | Kunci sudah dimuat (`key_ready`) |
| LEDR1 | Chip sedang bekerja (`busy`) |
| LEDR2 | Frame terakhir ditolak karena CRC (`crc_err`) |
| LEDR3 | Balasan diterima dan CRC-nya cocok |
| LEDR4 | Balasan tidak datang atau rusak |
| LEDR8, LEDR9 | Jalur UART dari chip dan ke chip sedang bernilai 0 |

LEDR1, LEDR8, dan LEDR9 hanya berkedip sebentar selama frame dikirim.

## Urutan demo

Setelah saklar diatur, tekan KEY1. Dua digit kiri adalah perintah, dua digit kanan adalah status.

| # | Saklar yang naik | 7-segmen | LED menyala | Yang ditunjukkan |
|---|---|---|---|---|
| 1 | SW0 | `01  E3` | 3 | Enkripsi ditolak karena kunci belum dimuat |
| 2 | SW1, SW0 | `03  00` | 3, 0 | Kunci dimuat |
| 3 | SW0 | `01  00` | 3, 0 | `KLMB=40%` dienkripsi |
| 4 | SW0, lalu SW8 / SW9 / keduanya | `dA07A5` `E2770d` `b0A5` | 3, 0 | Ciphertext `DA07A5E2770DB0A5`, tanpa menekan KEY1 |
| 5 | SW1 | `02  00` | 3, 0 | Ciphertext didekripsi |
| 6 | SW1, lalu SW8 / SW9 / keduanya | `4b4C4d` `423d34` `3025` | 3, 0 | Kembali ke `4B4C4D423D343025`, kode ASCII `KLMB=40%` |
| 7 | SW4, SW0 | `01  E1` | 3, 2, 0 | Satu bit rusak terdeteksi CRC |
| 8 | SW2, SW1, SW0 | `07  E2` | 3, 0 | Perintah tidak dikenal |
| 9 | SW5, SW0 | `01  00` | 3, 0 | Data beda 1 bit: ciphertext menjadi `47F879575523FC99`, 36 dari 64 bit berubah |
| 10 | tekan KEY0, bukan KEY1 | `--  --` | tidak ada | Reset menghapus kunci |
| 11 | SW3, SW1, SW0 | `03  00` | 3, 0 | Kunci resmi `FF..FF` dimuat |
| 12 | SW3, SW0 | `01  00` | 3, 0 | Ciphertext `E72C46C0F5945049`, sama dengan makalah PRESENT |

Turunkan SW8 dan SW9 kembali sebelum langkah berikutnya supaya status terlihat.

## Pemeriksaan otomatis

Tanpa DESim, dari folder `fpga/desim/sim`:

```sh
vsim -c -do cek.do
```

Di PowerShell, bila `vsim` belum ada di `PATH`:

```powershell
& "C:\altera_pro\26.3\questa_fse\win64\vsim.exe" -c -do cek.do
```

Hasil yang benar berakhir dengan `[PASS] tb_cek: SEMUA LANGKAH DEMO LOLOS`.

## Bila bermasalah

| Gejala | Kemungkinan penyebab dan solusi |
|---|---|
| `'vlog' is not recognized` atau `'vsim' is not recognized` | Questa tidak ada di `PATH`, lihat Persiapan langkah 3 |
| Pesan lisensi saat Start Simulation | Masih ada Questa lain yang terbuka |
| Status `E2` padahal ingin enkripsi | SW2..SW0 masih kosong. Atur saklar dulu, baru tekan KEY1 |
| Isi balasan `000000` | Kunci belum dimuat atau terhapus KEY0 (LEDR0 padam). Muat kunci lagi |
| Gagal memuat `.vpi` | `DESimulator` masih `modelsim`, atau folder DESim mengandung spasi |
| `Server setup failed` | DESim lain masih terbuka |
| Hasil lama masih muncul setelah RTL diubah | Tekan Stop Simulation, lalu Compile Testbench lagi |

Opsi `-t 1ns` di `run_sim.bat` jangan dihapus. DESim membatasi kecepatan simulasi berdasarkan satuan
waktu itu; dengan satuan 1 ps, batasnya 1000 kali lebih lambat.

## Status pengujian

- **Windows, Questa Altera Starter 2025.3 (29 Desember 2026):** proyek terkompilasi dan tersambung ke
  DESim, kunci termuat (`03  00`), dan enkripsi menampilkan `dA07A5`.
- **Linux, Icarus Verilog sebagai pengganti Questa:** langkah 1 sampai 8 dan reset dijalankan di GUI
  dan backend DESim yang dikompilasi dari sumber aslinya. Gambar di atas berasal dari sana. Semua
  langkah juga lolos di `tb_cek.sv`.
