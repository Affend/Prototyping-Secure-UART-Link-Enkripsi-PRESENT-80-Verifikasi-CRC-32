# LibreLane: RTL ke GDSII di SKY130

Folder ini mengubah RTL di `../src/` menjadi layout chip (GDSII) dengan LibreLane 3.0.3, PDK
`sky130A`, dan pustaka sel `sky130_fd_sc_hd`. RTL-nya sama persis dengan yang dikompilasi Quartus di
`../fpga/`. Hasil dan pembahasannya ada di [`../docs/analisis_librelane.md`](../docs/analisis_librelane.md).

| File | Isi |
|---|---|
| `config.json` | Daftar RTL, clock 50 MHz, utilisasi 45 %, dan dua perbaikan slew |
| `pin_order.cfg` | Letak pin: masukan di sisi kiri (W), keluaran di sisi kanan (E) |
| `runs/RUN_<tanggal>/` | Hasil run terakhir: log dan laporan tiap langkah, serta `final/` |

## Memasang LibreLane di Windows

LibreLane berjalan di Linux, jadi di Windows pakai WSL2 (minimal RAM 8 GB). Langkah ini mengikuti
dokumentasi resmi LibreLane 3.0.3.

1. Di PowerShell, pasang Ubuntu. Setelah itu buka "Ubuntu" dari Start Menu.

   ```powershell
   wsl --install -d Ubuntu
   ```

2. Di terminal Ubuntu, pasang `curl` dan `git`, lalu Nix. Jangan memasang Nix lewat `apt`.

   ```bash
   sudo apt-get install -y curl git
   ```

   ```bash
   curl --proto '=https' --tlsv1.2 -fsSL https://artifacts.nixos.org/nix-installer | sh -s -- install --no-confirm --extra-conf "
       extra-substituters = https://nix-cache.fossi-foundation.org
       extra-trusted-public-keys = nix-cache.fossi-foundation.org:3+K59iFwXqKsL7BNu6Guy0v+uTlwsxYQxjspXzqLYQs=
       extra-experimental-features = nix-command flakes
   "
   ```

3. Tutup terminal Ubuntu, buka lagi, lalu ambil LibreLane versi 3.0.3 dan uji instalasinya.

   ```bash
   git clone --branch 3.0.3 https://github.com/librelane/librelane ~/librelane
   ```

   ```bash
   nix-shell ~/librelane/shell.nix --run "librelane --smoke-test"
   ```

## Menjalankan

Dari root repo ini, masuk ke lingkungan LibreLane:

```bash
nix-shell ~/librelane/shell.nix
```

Lalu jalankan seluruh alur. PDK diunduh otomatis pada run pertama. Run ini memakan waktu sekitar
9 menit di mesin 4 core.

```bash
librelane librelane/config.json
```

Buka layout hasil run terakhir di KLayout:

```bash
librelane --last-run --flow OpenInKLayout librelane/config.json
```

## Isi `runs/` yang disimpan di Git

Satu run penuh berukuran ratusan MB. Yang disimpan adalah log, laporan `.rpt`, gambar layout, dan
folder `final/` (GDS, LEF, netlist, SDC, metrik). Basis data antara seperti `.odb`, `.def`, `.spef`,
dan `.sdf` diabaikan lewat `.gitignore` di folder ini dan muncul lagi bila alur dijalankan ulang.
