`timescale 1ns/1ps
// tb_crc32.sv : uji crc32 dengan "123456789" dan 500 pesan acak.
module tb_crc32;
  logic clk = 0, rst_n = 0, init = 0, en = 0;
  logic [7:0] data = 0;
  logic [31:0] crc;
  int errors = 0, checks = 0;

  crc32 dut (.*);
  always #10 clk = ~clk;

  // Acuan independen: rumus non-reflected 0x04C11DB7, satu bit per langkah
  logic [31:0] ref_q;
  function automatic logic [31:0] ref_next(input logic [31:0] c, input logic [7:0] d);
    logic [31:0] r; logic fb;
    r = c;
    for (int i = 0; i < 8; i++) begin
      fb = r[31] ^ d[i];
      r  = {r[30:0], 1'b0} ^ (fb ? 32'h04C11DB7 : 32'd0);
    end
    ref_next = r;
  endfunction
  function automatic logic [31:0] reflect(input logic [31:0] x);
    for (int i = 0; i < 32; i++) reflect[i] = x[31-i];
  endfunction

  task automatic put(input logic [7:0] d, input logic first);
    @(negedge clk);
    data = d; en = 1; init = first;
    ref_q = ref_next(first ? 32'hFFFFFFFF : ref_q, d);
    @(negedge clk);
    en = 0; init = 0;
  endtask

  task automatic check(input string nama, input logic [31:0] exp);
    checks++;
    if (crc !== exp) begin
      errors++;
      $display("[FAIL] %s: dapat %08h, seharusnya %08h", nama, crc, exp);
    end
  endtask

  int len;
  initial begin
    repeat (3) @(negedge clk);
    rst_n = 1;
    for (int i = 0; i < 9; i++) put(8'h31 + 8'(i), i == 0);
    check("123456789", 32'hCBF43926);
    $display("CRC-32(\"123456789\") = %08h", crc);
    for (int m = 0; m < 500; m++) begin
      len = $urandom_range(1, 20);
      for (int i = 0; i < len; i++) put(8'($urandom), i == 0);
      check("acak", ~reflect(ref_q));
    end
    if (errors == 0) $display("[PASS] tb_crc32: %0d pemeriksaan lolos", checks);
    else             $display("[FAIL] tb_crc32: %0d dari %0d gagal", errors, checks);
    $finish;
  end
endmodule
