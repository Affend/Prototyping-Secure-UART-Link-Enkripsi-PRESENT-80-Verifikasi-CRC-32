`timescale 1ns/1ps
// tb_uart.sv : loopback uart_tx ke uart_rx untuk 256 nilai byte, pengukuran
// lebar bit, lalu byte dengan stop bit salah dan glitch yang harus dibuang.
module tb_uart;
  localparam real BIT_NS = 1.0e9 / 115200.0;
  logic clk = 0, rst_n = 0, tick16, start = 0, ready, tx, valid;
  logic ext_mode = 0, ext = 1;
  logic [7:0] data = 0, q;
  int errors = 0, checks = 0, n_valid = 0;

  baud_gen u_b (.clk, .rst_n, .tick16);
  uart_tx  u_t (.clk, .rst_n, .tick16, .start, .data, .tx, .ready);
  uart_rx  u_r (.clk, .rst_n, .tick16, .rx(ext_mode ? ext : tx), .data(q), .valid);
  always #10 clk = ~clk;
  always @(posedge clk) if (valid) n_valid <= n_valid + 1;

  task automatic check(input string nama, input logic ok);
    checks++;
    if (!ok) begin errors++; $display("[FAIL] %s", nama); end
  endtask

  task automatic ext_byte(input logic [7:0] d, input logic stop);
    ext = 0; #(BIT_NS);
    for (int i = 0; i < 8; i++) begin ext = d[i]; #(BIT_NS); end
    ext = stop; #(BIT_NS);
    ext = 1; #(2*BIT_NS);
  endtask

  realtime t0, w;
  int n0;
  initial begin
    repeat (3) @(negedge clk);
    rst_n = 1;
    for (int i = 0; i < 256; i++) begin
      n0 = n_valid;
      while (!ready) @(negedge clk);
      data = 8'(i); start = 1; @(negedge clk); start = 0;
      if (i == 255) begin                       // 0xFF: start bit diapit dua '1'
        @(negedge tx); t0 = $realtime; @(posedge tx); w = $realtime - t0;
        $display("lebar 1 bit = %0.0f ns (ideal %0.0f ns)", w, BIT_NS);
        check("lebar bit di luar 2%", w > 0.98*BIT_NS && w < 1.02*BIT_NS);
      end
      @(negedge clk);
      while (!ready) @(negedge clk);
      check("jumlah byte loopback", n_valid == n0 + 1);
      check("isi byte loopback", q === 8'(i));
    end
    ext_mode = 1; #(2*BIT_NS);
    n0 = n_valid; ext_byte(8'h3C, 1'b1);
    check("byte luar normal", n_valid == n0 + 1 && q === 8'h3C);
    n0 = n_valid; ext_byte(8'h3C, 1'b0);
    check("stop bit salah harus dibuang", n_valid == n0);
    ext = 0; #(BIT_NS/4); ext = 1; #(12*BIT_NS);
    check("glitch pendek harus diabaikan", n_valid == n0);
    if (errors == 0) $display("[PASS] tb_uart: %0d pemeriksaan lolos", checks);
    else             $display("[FAIL] tb_uart: %0d dari %0d gagal", errors, checks);
    $finish;
  end
endmodule
