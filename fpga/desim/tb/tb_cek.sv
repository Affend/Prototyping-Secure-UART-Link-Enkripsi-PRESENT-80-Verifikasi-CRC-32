`timescale 1ns/1ns
// tb_cek.sv : pemeriksaan otomatis wrapper DESim tanpa GUI. Menekan saklar dan
// tombol seperti pengguna, lalu membandingkan LED dan 7-segmen dengan golden model.
module tb_cek;
  import golden_pkg::*;
  localparam logic [63:0] CT_50 = 64'h47F879575523FC99;   // encrypt("KLMB=50%") dari tb/golden_model.py

  logic       CLOCK_50 = 0;
  logic [3:0] KEY = '1;                     // dilepas sejak awal, sama seperti DESim
  logic [9:0] SW = '0, LEDR;
  logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
  int         gagal = 0, no = 0;

  top dut (.*);
  always #10 CLOCK_50 = ~CLOCK_50;

  // Kebalikan dekoder 7-segmen, ditulis terpisah dari yang ada di top.sv.
  // Huruf kecil supaya sama dengan keluaran %h.
  function automatic string huruf(input logic [6:0] s);
    logic [6:0] nyala;
    nyala = ~s;
    case (nyala)
      7'h3F: huruf = "0";  7'h06: huruf = "1";  7'h5B: huruf = "2";  7'h4F: huruf = "3";
      7'h66: huruf = "4";  7'h6D: huruf = "5";  7'h7D: huruf = "6";  7'h07: huruf = "7";
      7'h7F: huruf = "8";  7'h6F: huruf = "9";  7'h77: huruf = "a";  7'h7C: huruf = "b";
      7'h39: huruf = "c";  7'h5E: huruf = "d";  7'h79: huruf = "e";  7'h71: huruf = "f";
      7'h40: huruf = "-";  7'h00: huruf = " ";
      default: huruf = "?";
    endcase
  endfunction

  function automatic string layar();
    layar = {huruf(HEX5), huruf(HEX4), huruf(HEX3), huruf(HEX2), huruf(HEX1), huruf(HEX0)};
  endfunction

  task automatic cek(input string apa, input string dapat, input string harus);
    if (dapat != harus) begin
      gagal++;
      $display("[FAIL] %s: tampil '%s', seharusnya '%s'", apa, dapat, harus);
    end
  endtask

  task automatic tekan(input int k);
    @(negedge CLOCK_50) KEY[k] = 0;
    repeat (20) @(negedge CLOCK_50);
    KEY[k] = 1;
    repeat (20) @(negedge CLOCK_50);
  endtask

  // Kirim satu frame lalu periksa keempat halaman HEX dan LED[4:0]
  task automatic kirim(input string nama, input logic [5:0] sw, input string status,
                       input logic [63:0] isi, input logic [4:0] led);
    string h;
    int    awal;
    no++;
    awal = gagal;
    SW = {4'b0000, sw};
    tekan(1);
    cek({nama, ", status sebelum balasan"}, layar(), $sformatf("0%0d  --", sw[2:0]));
    for (int t = 0; (t < 400_000) && !(LEDR[3] || LEDR[4]); t++) @(negedge CLOCK_50);
    // busy baru padam setelah stop bit terakhir selesai dikirim
    for (int t = 0; (t < 2_000) && LEDR[1]; t++) @(negedge CLOCK_50);
    h = $sformatf("%016h", isi);
    cek({nama, ", status"}, layar(), $sformatf("0%0d  %s", sw[2:0], status));
    SW[9:8] = 2'd1; #100 cek({nama, ", halaman 1"}, layar(), h.substr(0, 5));
    SW[9:8] = 2'd2; #100 cek({nama, ", halaman 2"}, layar(), h.substr(6, 11));
    SW[9:8] = 2'd3; #100 cek({nama, ", halaman 3"}, layar(), {h.substr(12, 15), "  "});
    SW[9:8] = 2'd0;
    if (LEDR !== {5'b00000, led}) begin
      gagal++;
      $display("[FAIL] %s: LEDR=%b, seharusnya %b", nama, LEDR, {5'b00000, led});
    end
    if (gagal == awal) $display("[PASS] %0d. %s", no, nama);
  endtask

  initial begin
    repeat (10) @(negedge CLOCK_50);
    cek("Setelah menyala", layar(), "--  --");
    if (LEDR !== '0) begin gagal++; $display("[FAIL] LEDR setelah menyala: %b", LEDR); end

    // LED: [4]=putus [3]=balasan_ok [2]=crc_err [1]=busy [0]=key_ready
    kirim("Enkripsi sebelum kunci dimuat",        6'b000_001, "e3", RSP_NOKEY[95:32], 5'b01000);
    kirim("Muat kunci proyek",                    6'b000_011, "00", RSP_OK0[95:32],   5'b01001);
    kirim("Enkripsi KLMB=40%",                    6'b000_001, "00", RSP_ENC[95:32],   5'b01001);
    kirim("Dekripsi hasil enkripsi",              6'b000_010, "00", RSP_DEC[95:32],   5'b01001);
    kirim("Satu bit frame dirusak",               6'b010_001, "e1", RSP_CRC[95:32],   5'b01101);
    kirim("Perintah 7 tidak dikenal",             6'b000_111, "e2", RSP_CMD[95:32],   5'b01001);
    kirim("Enkripsi KLMB=50% (satu bit berubah)", 6'b100_001, "00", CT_50, 5'b01001);
    kirim("Dekripsi kembali ke KLMB=50%",         6'b000_010, "00", "KLMB=50%",       5'b01001);

    tekan(0);
    cek("Setelah reset", layar(), "--  --");
    kirim("Setelah reset, kunci hilang",          6'b000_001, "e3", RSP_NOKEY[95:32], 5'b01000);
    kirim("Muat kunci resmi FF..FF",              6'b001_011, "00", RSP_OK0[95:32],   5'b01001);
    kirim("Test vector resmi 00..00",             6'b001_001, "00", RSP_ENC0[95:32],  5'b01001);

    // Kabel dari chip putus: wrapper harus menyalakan LEDR[4], bukan menunggu selamanya
    no++;
    force dut.uart_ke_laptop = 1'b1;
    SW = 10'b00_0000_0001;
    tekan(1);
    for (int t = 0; (t < 400_000) && !(LEDR[3] || LEDR[4]); t++) @(negedge CLOCK_50);
    if (LEDR[4:3] !== 2'b10) begin gagal++; $display("[FAIL] %0d. Kabel putus: LEDR=%b", no, LEDR); end
    else $display("[PASS] %0d. Kabel balasan putus", no);
    release dut.uart_ke_laptop;

    if (gagal == 0) $display("[PASS] tb_cek: SEMUA LANGKAH DEMO LOLOS");
    else            $display("[FAIL] tb_cek: %0d kesalahan", gagal);
    $finish;
  end
endmodule
