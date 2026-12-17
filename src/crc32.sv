// crc32.sv : CRC-32 IEEE 802.3 (reflected 0xEDB88320), 8 bit per clock.
module crc32 (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        init,    // 1 bersama en: byte ini adalah byte pertama
  input  logic        en,
  input  logic [7:0]  data,
  output logic [31:0] crc      // sudah di-XOR 0xFFFFFFFF
);

  logic [31:0] crc_q;

  function automatic logic [31:0] next_crc(input logic [31:0] c, input logic [7:0] d);
    logic [31:0] r;
    r = c ^ {24'd0, d};
    for (int i = 0; i < 8; i++) r = r[0] ? ((r >> 1) ^ 32'hEDB88320) : (r >> 1);
    next_crc = r;
  endfunction

  always_ff @(posedge clk) begin
    if (!rst_n)    crc_q <= 32'hFFFFFFFF;
    else if (en)   crc_q <= next_crc(init ? 32'hFFFFFFFF : crc_q, data);
    else if (init) crc_q <= 32'hFFFFFFFF;
  end

  assign crc = ~crc_q;

endmodule
