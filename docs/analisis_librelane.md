# Analisis LibreLane: `slink_top` di SKY130

Tanggal run: 29 Desember 2026. Folder: `librelane/runs/RUN_2026-12-29_10-37-28/`.
Alat: LibreLane 3.0.3, PDK `sky130A`, pustaka `sky130_fd_sc_hd`, clock 50 MHz (20 ns).
RTL di `src/` tidak diubah sama sekali; file yang sama dipakai proyek Quartus di `fpga/`.

## Ringkasan

| Pemeriksaan | Hasil |
|---|---|
| DRC (Magic dan KLayout) | 0 pelanggaran |
| LVS (Netgen) | 0 perbedaan |
| Antena | 0 pelanggaran |
| Setup dan hold, 9 sudut | Terpenuhi, TNS 0 |
| Max slew dan max capacitance | 0 pelanggaran |
| Simulasi netlist akhir | 9 dari 9 skenario PASS |
| Ukuran die | 292,2 × 303,0 µm (0,0885 mm²) |
| Daya (nom_tt, 50 MHz) | 2,26 mW |

![Layout slink_top](diagrams/layout_slink_top.png)

## Langkah demi langkah

LibreLane menjalankan 76 langkah. Langkah itu bisa dikelompokkan menjadi sembilan tahap. Nomor di
kolom kedua adalah awalan nama folder di dalam `runs/`.

| Tahap | Folder | Apa yang terjadi | Hasil di proyek ini |
|---|---|---|---|
| 1. Lint | 01–04 | Verilator memeriksa penulisan RTL | Tidak ada error atau warning |
| 2. Sintesis | 05–09 | Yosys mengubah RTL menjadi sel standar SKY130 | 3.053 sel, 541 flip-flop |
| 3. STA awal | 10–12 | OpenSTA memeriksa timing tanpa kabel | Setup +1,96 ns, hold +0,029 ns |
| 4. Floorplan dan daya | 13–23 | Ukuran die, baris sel, dan jaringan VPWR/VGND dibuat | Core 78.742 µm² |
| 5. Placement | 24–34 | Sel diletakkan, lalu buffer disisipkan pada net yang berat | 657 buffer disisipkan |
| 6. Clock tree | 35–38 | Clock dibagi rata ke semua flip-flop, hold diperbaiki | Skew 0,28 ns, 273 buffer hold |
| 7. Routing | 39–51 | Kabel digambar di met1 sampai met5 | 157,6 mm kabel, 0 pelanggaran |
| 8. STA akhir | 52–56 | Parasitik kabel diekstrak, timing dan daya dihitung ulang | Setup +6,16 ns, hold +0,092 ns |
| 9. Signoff | 57–76 | GDS ditulis, lalu DRC, LVS, dan antena diperiksa | Semua bersih |

## Sintesis (Yosys)

Laporan: `06-yosys-synthesis/reports/stat.rpt`.

- 3.053 sel dengan luas 35.582 µm², setara 9.479 gerbang NAND2 (`nand2_1` = 3,7536 µm²).
- 541 flip-flop `dfxtp_2`, yaitu 32,3 % dari luas.
- Sel kombinasional terbanyak: `o211a` 335, `or2` 288, `a22o` 202, `nand2` 145, `a221o` 135. Sel
  AND-OR seperti ini berasal dari multiplekser pada register kunci dan data.
- XOR dan XNOR berjumlah 219. Sumbernya addRoundKey, CRC-32, dan pembanding CRC.

Pembagian per modul diambil dari sintesis terpisah dengan hierarki dipertahankan
(`SYNTH_HIERARCHY_MODE=keep`). Totalnya 3.201 sel, sedikit lebih besar dari run utama karena optimasi
antarmodul tidak terjadi.

| Modul | Sel | Flip-flop | Luas (µm²) | Porsi luas |
|---|---|---|---|---|
| `present_keysched` | 1.150 | 255 | 13.279 | 36,4 % |
| `present_core` (tanpa key schedule) | 934 | 74 | 10.444 | 28,7 % |
| `frame_ctrl` | 626 | 132 | 7.376 | 20,2 % |
| `crc32` | 286 | 32 | 2.964 | 8,1 % |
| `uart_tx` | 90 | 20 | 1.076 | 3,0 % |
| `uart_rx` | 93 | 23 | 1.062 | 2,9 % |
| `baud_gen` | 22 | 5 | 246 | 0,7 % |

`present_keysched` paling besar karena menyimpan tiga register 80 bit: `key_master`, `key_dec`, dan
`key_work`. Register `key_dec` ada supaya dekripsi bisa langsung mulai dari kunci ronde ke-32. Jadi
porsi ini adalah harga dari dekripsi yang secepat enkripsi.

Yosys juga menambah 8 flip-flop di modul ini. S-box dikenali sebagai ROM, lalu register alamatnya
digabung ke ROM tersebut (`97.5. MEMORY_DFF` di log). Fungsinya tetap sama, dan ini dibuktikan oleh
simulasi netlist di bawah.

## Timing (OpenSTA)

Laporan: `12-openroad-staprepnr/summary.rpt` dan `55-openroad-stapostpnr/summary.rpt`. TNS setup dan
hold nol di semua sudut.

| Sudut | Setup sebelum layout | Setup sesudah layout | Hold sesudah layout |
|---|---|---|---|
| nom_tt_025C_1v80 | +8,12 ns | +12,52 ns | +0,310 ns |
| nom_ss_100C_1v60 | +1,96 ns | +6,43 ns | +0,846 ns |
| nom_ff_n40C_1v95 | +10,78 ns | +13,63 ns | +0,099 ns |
| max_ss_100C_1v60 (setup terburuk) | – | **+6,16 ns** | +0,862 ns |
| max_ff_n40C_1v95 (hold terburuk) | – | +13,56 ns | **+0,092 ns** |

Slack setup membaik setelah layout. Sebelum layout belum ada buffer, sehingga satu gerbang kecil
harus menggerakkan puluhan beban. Setelah penyisipan buffer, beban itu terbagi.

Clock maksimum dihitung dari periode dikurangi slack:

- Sudut terburuk `max_ss`: 20 − 6,158 = 13,842 ns, jadi **72,2 MHz**.
- Kondisi nominal `nom_tt`, jalur antar-register (slack 13,211 ns): 6,789 ns, jadi 147,3 MHz.

### Jalur kritis

Jalur setup terburuk berawal di `u_crc.crc_q[15]` dan berakhir di register kunci di `u_core.u_key`.
Total tundaan datanya 13,30 ns.

| Bagian jalur | Sel | Tundaan | Asal di RTL |
|---|---|---|---|
| Keluar dari register CRC | `dfxtp_2` | 0,69 ns | `crc32.sv`, `crc_q` |
| Banding 1 bit CRC | `xnor2_2` | 0,30 ns | `frame_ctrl.sv`, `crc_rx == crc_val` |
| Gabung hasil 32 bit | `or4_2`, `or4_2`, `or3_2` | 4,78 ns | `crc_ok` |
| Keputusan S_CHECK | `nor3_4` | 0,55 ns | `go_key` / `go_crypt` |
| Buffer fanout | 6 × `clkbuf_2`, 1 × `buf_4` | 3,76 ns | Satu sinyal kendali ke puluhan bit kunci |
| Pemilih isi register | `o22a`, `nand2`, `o21a`, `inv`, `mux2` × 2 | 3,16 ns | `if (key_load) … else if (init)` di `present_keysched.sv` |

Dua penyumbang terbesarnya adalah pembanding CRC 32 bit (36 %) dan buffer fanout (28 %). Tundaan
kabelnya sendiri di bawah 1 %. Pengaruh kabel muncul sebagai beban yang memperlambat gerbang.

Kalau clock perlu dinaikkan, hasil `crc_ok` bisa disimpan dulu di satu flip-flop sebelum dipakai di
S_CHECK. Jalurnya terpotong dua dengan biaya satu clock per frame, yang tidak terasa dibanding satu
bit UART selama 432 clock.

## Floorplan dan placement (OpenROAD)

- Die 292,235 × 302,955 µm. Core 281,06 × 280,16 µm atau 78.742 µm².
- Target utilisasi 45 % dari luas hasil sintesis. Setelah buffer dan clock tree masuk, utilisasi akhir
  menjadi 58,5 % (46.088 µm²).

| Isi core | Luas (µm²) | Porsi luas sel |
|---|---|---|
| Logika kombinasional dan inverter | 24.388 | 52,9 % |
| Flip-flop | 11.507 | 25,0 % |
| Buffer timing dan hold (936 sel) | 6.775 | 14,7 % |
| Clock tree (158 sel) | 2.013 | 4,4 % |
| Tap dan sel antena | 1.404 | 3,0 % |

Luas chip ini ditentukan oleh **logika**. Pin hanya 7, jadi keliling die jauh dari penuh. Routing
juga selesai tanpa pelanggaran, jadi bukan kabel yang memaksa die membesar.

## Daya

Laporan: `55-openroad-stapostpnr/nom_tt_025C_1v80/power.rpt`.

| Kelompok | Internal | Switching | Leakage | Total | Porsi |
|---|---|---|---|---|---|
| Clock tree | 0,634 mW | 0,493 mW | 26 nW | 1,127 mW | 50,0 % |
| Flip-flop | 1,078 mW | 0,001 mW | 5 nW | 1,079 mW | 47,9 % |
| Kombinasional | 0,014 mW | 0,035 mW | 14 nW | 0,049 mW | 2,2 % |
| **Total** | **1,726 mW** | **0,529 mW** | **45 nW** | **2,255 mW** | |

Hampir 98 % daya habis untuk clock dan flip-flop, karena semua flip-flop menerima clock setiap siklus
walaupun isinya tidak berubah. Karena itu blok yang dominan adalah blok dengan flip-flop terbanyak.
Perkiraan per modul dari netlist sintesis (tanpa clock tree dan kabel) menunjukkan
`present_keysched` 47 %, `frame_ctrl` 24 %, dan sisa `present_core` 14 %.

Cara menghemat yang paling masuk akal adalah *clock gating* pada `key_master` dan `key_dec`, karena
160 flip-flop itu hanya berubah saat kunci dimuat.

Angka daya ini memakai aktivitas sinyal bawaan OpenSTA, bukan hasil simulasi. Porsi kombinasional bisa
lebih besar ketika enkripsi sedang berjalan.

## Routing dan signoff

- Panjang kabel 157.602 µm dengan 32.850 via. Net terpanjang adalah akar clock, 776 µm.
- Pelanggaran detailed routing turun per iterasi: 3004, 1647, 1678, 293, 4, 0. Routing ulang
  setelah perbaikan antena: 264, 67, 36, 0.
- 10 dioda antena dipasang. Pelanggaran antena akhir 0.
- DRC Magic 0, DRC KLayout 0, beda GDS Magic dan KLayout (XOR) 0, LVS 0.
- IR drop terburuk 0,44 mV di VPWR dan 0,53 mV di VGND, sekitar 0,03 % dari 1,8 V.

Satu catatan tersisa: akar clock `clkbuf_0_clk` menggerakkan 16 beban, melewati batas fanout 10.
LibreLane tidak menganggapnya sebagai kegagalan. Slew di titik itu 0,31 ns, masih di bawah batas
0,75 ns.

## Masalah yang ditemukan dan diperbaiki

Run pertama sudah bersih DRC, LVS, dan timing, tetapi masih punya **1.122 pelanggaran max slew** di
sudut `ss`. Slew adalah lama sinyal berpindah dari 0 ke 1. Ada dua penyebab.

1. **Sel yang salah dipakai sebagai buffer.** Dari 1.122 pelanggaran, 919 digerakkan oleh
   `clkdlybuf4s25_1`. Sel penunda ini lemah di sudut lambat. Sel tersebut dilarang lewat
   `EXTRA_EXCLUDED_CELLS`, dan pelanggaran turun menjadi 741.
2. **Perkiraan kabel terlalu optimis.** PDK tidak mengisi `LAYERS_RC`, sehingga OpenROAD memakai angka dari tech LEF,
   yaitu 0,081 fF/µm. Hasil ekstraksi rata-rata 0,173 fF/µm. Akibatnya alat perbaikan mengira net sudah aman.
   Nilai RC SKY130 dimasukkan lewat `LAYERS_RC`, dan perkiraannya menjadi 0,163 fF/µm.

| | Run pertama | Hanya perbaikan 1 | Kedua perbaikan (run akhir) |
|---|---|---|---|
| Pelanggaran max slew | 1.122 | 741 | **0** |
| Slack setup terburuk | +3,94 ns | +5,34 ns | **+6,16 ns** |
| Clock maksimum sudut terburuk | 62,3 MHz | 68,2 MHz | **72,2 MHz** |

Batas 0,75 ns berasal dari konfigurasi PDK untuk LibreLane. Batas pustaka selnya sendiri 1,5 ns.

## Simulasi netlist akhir

`final/nl/slink_top.nl.v` disimulasikan dengan Icarus Verilog 13.0, model sel SKY130, dan testbench
`tb_slink_top`. Semua 9 skenario PASS, termasuk test vector resmi PRESENT-80
(`00..00` dengan kunci `FF..FF` menjadi `E72C46C0F5945049`). Waktu simulasinya 23.142,6 µs, sama
dengan simulasi RTL.

Pemeriksaan cakupan state dilepas untuk simulasi ini, karena nama `dut.u_ctrl.state` tidak ada lagi
setelah sintesis. Simulasi ini memakai tundaan satuan, jadi yang dibuktikan adalah fungsinya. Timing
dibuktikan oleh STA.

## FPGA dibanding ASIC

Angka FPGA berasal dari [`fase0_hasil.md`](fase0_hasil.md).

| Besaran | FPGA (Cyclone 10 GX, 20 nm) | ASIC (SKY130, 130 nm) |
|---|---|---|
| Logika | 459 ALM dari 80.330 | 3.053 sel (sintesis), setara 9.479 NAND2 |
| Flip-flop | 538 | 541 |
| Luas | Tidak dilaporkan per desain | Die 0,0885 mm² |
| Slack setup terburuk pada 50 MHz | +14,41 ns | +6,16 ns |
| Slack hold terburuk | +0,020 ns | +0,092 ns |
| Clock maksimum, sudut terburuk | 178,95 MHz | 72,2 MHz |
| Daya | Belum diukur | 2,26 mW (perkiraan, kondisi nominal) |
| Waktu proses | 1 menit 29 detik | Sekitar 9 menit |
| Bisa diubah setelah jadi | Ya | Tidak |

FPGA lebih cepat di sini karena prosesnya 20 nm, sedangkan SKY130 130 nm. Perbandingan ini tidak
menunjukkan bahwa FPGA lebih cepat daripada ASIC pada teknologi yang sama. Keduanya melewati target
50 MHz, dan UART 115200 baud tetap menjadi pembatas kecepatan sistem.

Yang belum ada untuk melengkapi tabel ini: daya FPGA dari Power Analyzer Quartus dan jalur kritis FPGA
dari Timing Analyzer.
