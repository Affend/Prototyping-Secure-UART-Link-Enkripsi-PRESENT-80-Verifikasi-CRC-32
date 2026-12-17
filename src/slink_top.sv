// slink_top.sv : top-level chip Secure UART Link (7 pin sinyal).
module slink_top #(
  parameter int CLK_HZ = 50_000_000,
  parameter int BAUD   = 115_200
)(
  input  logic clk,
  input  logic rst_n,
  input  logic uart_rx,
  output logic uart_tx,
  output logic busy,
  output logic key_ready,
  output logic crc_err
);

  logic        tick16;
  logic [7:0]  rx_data, tx_data, crc_data;
  logic        rx_valid, tx_start, tx_ready, crc_init, crc_en;
  logic [31:0] crc_val;
  logic        key_load, core_start, core_mode, core_done;
  logic [79:0] key_bus;
  logic [63:0] core_din, core_dout;

  baud_gen #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_baud (.clk, .rst_n, .tick16);

  uart_rx u_rx (.clk, .rst_n, .tick16, .rx(uart_rx), .data(rx_data), .valid(rx_valid));

  uart_tx u_tx (.clk, .rst_n, .tick16, .start(tx_start), .data(tx_data),
                .tx(uart_tx), .ready(tx_ready));

  crc32 u_crc (.clk, .rst_n, .init(crc_init), .en(crc_en), .data(crc_data), .crc(crc_val));

  present_core u_core (
    .clk, .rst_n, .key_load, .key_in(key_bus),
    .start(core_start), .mode(core_mode), .data_in(core_din),
    .data_out(core_dout), .key_ready, .done(core_done)
  );

  frame_ctrl u_ctrl (
    .clk, .rst_n,
    .rx_data, .rx_valid,
    .tx_data, .tx_start, .tx_ready,
    .crc_init, .crc_en, .crc_data, .crc_val,
    .key_load, .key_out(key_bus),
    .core_start, .core_mode, .core_din, .core_dout, .core_done, .key_ready,
    .busy, .crc_err
  );

endmodule
