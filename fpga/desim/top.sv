// top.sv : wrapper papan DE1-SoC / DESim untuk Secure UART Link.
// Semua urusan papan (saklar, tombol, LED, 7-segmen, reset saat menyala) ada di
// sini. Core slink_top dipakai apa adanya dari ../../src.
//
//   SW[2:0]  perintah: 1 = enkripsi, 2 = dekripsi, 3 = muat kunci, lainnya tidak dikenal
//   SW[3]    1 = kunci dan data dari test vector resmi, 0 = kunci dan data proyek
//   SW[4]    1 = rusak satu bit frame di jalan
//   SW[5]    1 = ubah satu bit data proyek (40% menjadi 50%)
//   SW[9:8]  halaman tampilan HEX
//   KEY[0]   reset (aktif rendah)
//   KEY[1]   kirim frame (aktif rendah)
module top (
  input  logic       CLOCK_50,
  /* verilator lint_off UNUSEDSIGNAL */  // lebar port mengikuti papan, tidak semua dipakai
  input  logic [3:0] KEY,
  input  logic [9:0] SW,
  /* verilator lint_on UNUSEDSIGNAL */
  output logic [6:0] HEX0,
  output logic [6:0] HEX1,
  output logic [6:0] HEX2,
  output logic [6:0] HEX3,
  output logic [6:0] HEX4,
  output logic [6:0] HEX5,
  output logic [9:0] LEDR
);

  // Sinkronisasi KEY[0]. Nilai awal 0 membuat reset aktif 4 clock saat menyala,
  // karena tombol di DESim mulai dalam keadaan dilepas.
  /* verilator lint_off PROCASSINIT */
  logic [3:0] rst_sync = '0;
  /* verilator lint_on PROCASSINIT */
  logic       rst_n;
  always_ff @(posedge CLOCK_50) rst_sync <= {rst_sync[2:0], KEY[0]};
  assign rst_n = rst_sync[3];

  // Satu pulsa kirim setiap kali KEY[1] ditekan
  logic [2:0] key_sync;
  logic       kirim;
  always_ff @(posedge CLOCK_50) begin
    if (!rst_n) key_sync <= 3'b111;
    else        key_sync <= {key_sync[1:0], KEY[1]};
  end
  assign kirim = key_sync[2] && !key_sync[1];

  // ---- Dua sisi tautan: laptop (demo_host) dan chip (slink_top) ----
  logic        uart_ke_chip, uart_ke_laptop;
  logic        busy, key_ready, crc_err;
  logic        terkirim, selesai, balasan_ok, putus;
  logic [7:0]  cmd, status;
  logic [63:0] payload;

  demo_host u_host (
    .clk(CLOCK_50), .rst_n, .kirim,
    .perintah(SW[2:0]), .resmi(SW[3]), .rusak(SW[4]), .ubah(SW[5]),
    .uart_tx(uart_ke_chip), .uart_rx(uart_ke_laptop),
    .terkirim, .selesai, .balasan_ok, .putus, .cmd, .status, .payload
  );

  slink_top u_chip (
    .clk(CLOCK_50), .rst_n,
    .uart_rx(uart_ke_chip), .uart_tx(uart_ke_laptop),
    .busy, .key_ready, .crc_err
  );

  // ---- LED ----
  assign LEDR[0]   = key_ready;
  assign LEDR[1]   = busy;
  assign LEDR[2]   = crc_err;
  assign LEDR[3]   = balasan_ok;        // CRC balasan cocok
  assign LEDR[4]   = putus;             // balasan tidak datang atau rusak
  assign LEDR[7:5] = '0;
  assign LEDR[8]   = !uart_ke_laptop;   // menyala saat jalur bernilai 0
  assign LEDR[9]   = !uart_ke_chip;

  // ---- 7-segmen ----
  localparam logic [4:0] KOSONG = 5'd16, STRIP = 5'd17;
  logic [5:0][4:0] dg;                  // dg[5] = HEX5 (paling kiri)

  always_comb begin
    dg = {6{KOSONG}};
    case (SW[9:8])
      2'd0: begin                       // perintah di kiri, status di kanan
        dg[5:4] = terkirim ? {1'b0, cmd[7:4], 1'b0, cmd[3:0]} : {2{STRIP}};
        dg[1:0] = selesai  ? {1'b0, status[7:4], 1'b0, status[3:0]} : {2{STRIP}};
      end
      2'd1: for (int i = 0; i < 6; i++) dg[i] = {1'b0, payload[40 + 4*i +: 4]};
      2'd2: for (int i = 0; i < 6; i++) dg[i] = {1'b0, payload[16 + 4*i +: 4]};
      default: for (int i = 0; i < 4; i++) dg[i + 2] = {1'b0, payload[4*i +: 4]};
    endcase
  end

  // Segmen aktif rendah, urutan gfedcba
  function automatic logic [6:0] seg7(input logic [4:0] d);
    case (d)
      5'h00: seg7 = 7'b1000000;
      5'h01: seg7 = 7'b1111001;
      5'h02: seg7 = 7'b0100100;
      5'h03: seg7 = 7'b0110000;
      5'h04: seg7 = 7'b0011001;
      5'h05: seg7 = 7'b0010010;
      5'h06: seg7 = 7'b0000010;
      5'h07: seg7 = 7'b1111000;
      5'h08: seg7 = 7'b0000000;
      5'h09: seg7 = 7'b0010000;
      5'h0A: seg7 = 7'b0001000;
      5'h0B: seg7 = 7'b0000011;
      5'h0C: seg7 = 7'b1000110;
      5'h0D: seg7 = 7'b0100001;
      5'h0E: seg7 = 7'b0000110;
      5'h0F: seg7 = 7'b0001110;
      STRIP: seg7 = 7'b0111111;
      default: seg7 = 7'b1111111;
    endcase
  endfunction

  assign HEX0 = seg7(dg[0]);
  assign HEX1 = seg7(dg[1]);
  assign HEX2 = seg7(dg[2]);
  assign HEX3 = seg7(dg[3]);
  assign HEX4 = seg7(dg[4]);
  assign HEX5 = seg7(dg[5]);

endmodule
