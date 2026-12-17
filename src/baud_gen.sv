// baud_gen.sv : tick 16x baud. 50 MHz / (115200 x 16) = 27,13 dibulatkan ke 27.
module baud_gen #(
  parameter int CLK_HZ = 50_000_000,
  parameter int BAUD   = 115_200
)(
  input  logic clk,
  input  logic rst_n,
  output logic tick16
);

  localparam int DIV = (CLK_HZ + BAUD*8) / (BAUD*16);
  localparam int W   = $clog2(DIV + 1);
  localparam logic [W-1:0] LAST = W'(DIV - 1);

  logic [W-1:0] cnt;

  always_ff @(posedge clk) begin
    if (!rst_n)      cnt <= '0;
    else if (tick16) cnt <= '0;
    else             cnt <= cnt + 1'b1;
  end

  assign tick16 = (cnt == LAST);

endmodule
