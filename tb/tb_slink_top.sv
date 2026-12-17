`timescale 1ns/1ps
// tb_slink_top.sv : testbench sistem. Berperan sebagai laptop: mengirim frame
// lewat UART 115200 baud dan membandingkan balasan dengan golden model Python.
module tb_slink_top;
  import golden_pkg::*;
  localparam real BIT_NS = 1.0e9 / 115200.0;

  logic clk = 0, rst_n = 0, uart_rx = 1;
  logic uart_tx, busy, key_ready, crc_err;
  slink_top dut (.*);
  always #10 clk = ~clk;                        // 50 MHz

  // ---- Sinyal bantu agar waveform mudah dibaca ----
  int           skenario = 0;
  logic [7:0]   tx_byte = 0;                    // byte yang sedang dikirim laptop
  logic [111:0] balasan = 0;                    // 14 byte terakhir dari chip
  int           n_rx = 0, errors = 0;

  // ---- Laptop mengirim ----
  task automatic send_byte(input logic [7:0] d);
    tx_byte = d;
    uart_rx = 0; #(BIT_NS);
    for (int i = 0; i < 8; i++) begin uart_rx = d[i]; #(BIT_NS); end
    uart_rx = 1; #(BIT_NS);
  endtask

  // n byte dengan data rata kanan, byte teratas dikirim dulu
  task automatic send_frame(input logic [127:0] f, input int n);
    for (int i = n - 1; i >= 0; i--) send_byte(f[8*i +: 8]);
  endtask

  // ---- Laptop menerima ----
  logic [7:0] rb;
  initial forever begin
    @(negedge uart_tx);
    #(1.5*BIT_NS);
    for (int i = 0; i < 8; i++) begin rb[i] = uart_tx; #(BIT_NS); end
    if (uart_tx !== 1'b1) begin
      errors++; $display("[FAIL] stop bit balasan salah pada %0t", $time);
    end
    balasan = {balasan[103:0], rb};
    n_rx++;
  end

  // ---- Kirim, tunggu 14 byte balasan (dengan batas waktu), bandingkan ----
  task automatic transaksi(input string nama, input logic [127:0] f, input int n,
                           input logic [111:0] exp, input logic exp_key, input logic exp_crc);
    int t;
    skenario++;
    n_rx = 0;
    send_frame(f, n);
    t = 0;
    while ((n_rx < 14 || busy) && t < 400) begin #(BIT_NS); t++; end
    if (n_rx == 14 && balasan === exp && key_ready === exp_key && crc_err === exp_crc)
      $display("[PASS] %0d. %s", skenario, nama);
    else begin
      errors++;
      $display("[FAIL] %0d. %s (byte=%0d key_ready=%b crc_err=%b)", skenario, nama, n_rx, key_ready, crc_err);
      $display("       seharusnya %028h", exp);
    end
    $display("       balasan    %028h", balasan);
    #(5*BIT_NS);
  endtask

  // ---- Cakupan state frame_ctrl ----
  logic [8:0] state_seen = '0;
  always @(posedge clk) if (rst_n) state_seen[dut.u_ctrl.state] <= 1'b1;

  initial begin
    $timeformat(-6, 1, " us", 12);
    repeat (5) @(negedge clk);
    rst_n = 1;
    #(5*BIT_NS);

    transaksi("Enkripsi sebelum kunci dimuat, status E3", 128'(REQ_ENC), 14, RSP_NOKEY, 1'b0, 1'b0);
    transaksi("Muat kunci 00112233445566778899",          REQ_KEY,       16, RSP_OK0,   1'b1, 1'b0);
    transaksi("Enkripsi data sensor KLMB=40%",            128'(REQ_ENC), 14, RSP_ENC,   1'b1, 1'b0);
    transaksi("Dekripsi kembali menjadi KLMB=40%",        128'(REQ_DEC), 14, RSP_DEC,   1'b1, 1'b0);
    $display("       teks hasil dekripsi: \"%s\"", balasan[95:32]);
    transaksi("Satu bit terbalik di jalan, status E1",    128'(REQ_BAD), 14, RSP_CRC,   1'b1, 1'b1);
    transaksi("Perintah 07 tidak dikenal, status E2",     128'(REQ_UNK), 14, RSP_CMD,   1'b1, 1'b0);

    // Reset di tengah frame: kirim 6 dari 14 byte lalu reset
    send_frame(128'(REQ_ENC[111:64]), 6);
    @(negedge clk); rst_n = 0;
    repeat (5) @(negedge clk);
    if (busy !== 0 || key_ready !== 0 || crc_err !== 0 || uart_tx !== 1) begin
      errors++; $display("[FAIL] keluaran belum kembali ke kondisi awal saat reset");
    end
    rst_n = 1;
    #(5*BIT_NS);
    transaksi("Setelah reset di tengah frame, kunci hilang", 128'(REQ_ENC), 14, RSP_NOKEY, 1'b0, 1'b0);
    transaksi("Muat kunci FF..FF",                        REQ_KEYF,       16, RSP_OK0,  1'b1, 1'b0);
    transaksi("Test vector resmi: 00..00 jadi E72C46C0F5945049", 128'(REQ_ENC0), 14, RSP_ENC0, 1'b1, 1'b0);

    if (state_seen !== 9'h1FF) begin
      errors++; $display("[FAIL] ada state frame_ctrl yang belum dilewati: %b", state_seen);
    end else $display("Semua 9 state frame_ctrl sudah dilewati");
    $display("Waktu simulasi: %0t", $realtime);
    if (errors == 0) $display("[PASS] tb_slink_top: SEMUA SKENARIO LOLOS");
    else             $display("[FAIL] tb_slink_top: %0d kesalahan", errors);
    $finish;
  end
endmodule
