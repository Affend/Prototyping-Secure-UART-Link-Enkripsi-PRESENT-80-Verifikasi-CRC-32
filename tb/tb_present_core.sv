`timescale 1ns/1ps
// tb_present_core.sv : 4 test vector resmi, 200 vektor golden model Python,
// 2000 blok acak bolak-balik, dan pemeriksaan latensi 32 clock.
module tb_present_core;
  import golden_pkg::*;
  logic clk = 0, rst_n = 0, key_load = 0, start = 0, mode = 0;
  logic [79:0] key_in = 0;
  logic [63:0] data_in = 0, data_out;
  logic key_ready, done;
  int errors = 0, checks = 0;

  present_core dut (.*);
  always #10 clk = ~clk;

  int cyc = 0;
  always @(posedge clk) cyc <= cyc + 1;

  task automatic load_key(input logic [79:0] k);
    int t0;
    @(negedge clk); key_in = k; key_load = 1;
    @(negedge clk); key_load = 0; t0 = cyc;
    while (!key_ready) @(negedge clk);
    checks++;
    if (cyc - t0 != 31) begin
      errors++; $display("[FAIL] persiapan kunci %0d clock, seharusnya 31", cyc - t0);
    end
  endtask

  task automatic run(input logic m, input logic [63:0] d, output logic [63:0] q);
    int t0;
    @(negedge clk); data_in = d; mode = m; start = 1;
    @(negedge clk); start = 0; t0 = cyc;
    while (!done) @(negedge clk);
    q = data_out;
    checks++;
    if (cyc - t0 != 32) begin
      errors++; $display("[FAIL] latensi %0d clock, seharusnya 32", cyc - t0);
    end
  endtask

  task automatic check(input string nama, input logic [63:0] got, input logic [63:0] exp);
    checks++;
    if (got !== exp) begin
      errors++; $display("[FAIL] %s: dapat %016h, seharusnya %016h", nama, got, exp);
    end
  endtask

  logic [63:0] p, c, q;
  logic [79:0] k;
  initial begin
    repeat (3) @(negedge clk);
    rst_n = 1;
    for (int i = 0; i < N_VEC; i++) begin
      {p, k, c} = vec(i);
      load_key(k);
      run(1'b0, p, q); check("enkripsi", q, c);
      if (i < 4) $display("resmi %0d: P=%016h K=%020h C=%016h", i+1, p, k, q);
      run(1'b1, c, q); check("dekripsi", q, p);
    end
    for (int i = 0; i < 2000; i++) begin
      if (i % 50 == 0) load_key({16'($urandom), $urandom, $urandom});
      p = {$urandom, $urandom};
      run(1'b0, p, c);
      run(1'b1, c, q); check("bolak-balik", q, p);
    end
    if (errors == 0) $display("[PASS] tb_present_core: %0d pemeriksaan lolos", checks);
    else             $display("[FAIL] tb_present_core: %0d dari %0d gagal", errors, checks);
    $finish;
  end
endmodule
