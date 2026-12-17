// frame_ctrl.sv : FSM utama. Terima frame, cek CRC, jalankan cipher, balas.
// Urutan byte: payload dan CRC dikirim byte paling atas (MSB) lebih dulu.
module frame_ctrl (
  input  logic        clk,
  input  logic        rst_n,
  // dari uart_rx
  input  logic [7:0]  rx_data,
  input  logic        rx_valid,
  // ke uart_tx
  output logic [7:0]  tx_data,
  output logic        tx_start,
  input  logic        tx_ready,
  // ke crc32
  output logic        crc_init,
  output logic        crc_en,
  output logic [7:0]  crc_data,
  input  logic [31:0] crc_val,
  // ke present_core
  output logic        key_load,
  output logic [79:0] key_out,
  output logic        core_start,
  output logic        core_mode,
  output logic [63:0] core_din,
  input  logic [63:0] core_dout,
  input  logic        core_done,
  input  logic        key_ready,
  // status
  output logic        busy,
  output logic        crc_err
);

  localparam logic [7:0] SOF_REQ = 8'hA5, SOF_RSP = 8'h5A;
  localparam logic [7:0] CMD_ENC = 8'h01, CMD_DEC = 8'h02, CMD_KEY = 8'h03;
  localparam logic [7:0] ST_OK   = 8'h00, ST_CRC  = 8'hE1,
                         ST_CMD  = 8'hE2, ST_NOKEY = 8'hE3;
  localparam logic [3:0] TX_LEN  = 4'd14;   // SOF + STATUS + 8 payload + 4 CRC

  typedef enum logic [3:0] {
    S_IDLE, S_RX_CMD, S_RX_DATA, S_RX_CRC, S_CHECK,
    S_KEY, S_CRYPT, S_ERROR, S_TX
  } state_t;

  state_t      state;
  logic [7:0]  cmd, status;
  logic [79:0] buffer;      // payload masuk, lalu payload balasan di [63:0]
  logic [31:0] crc_rx;
  logic [3:0]  cnt;

  logic crc_ok, cmd_known, is_key, go_key, go_crypt, tx_fire;

  assign crc_ok    = (crc_rx == crc_val);
  assign is_key    = (cmd == CMD_KEY);
  assign cmd_known = is_key || (cmd == CMD_ENC) || (cmd == CMD_DEC);
  assign go_key    = (state == S_CHECK) && crc_ok && is_key;
  assign go_crypt  = (state == S_CHECK) && crc_ok && cmd_known && !is_key && key_ready;

  // Perintah ke present_core
  assign key_load   = go_key;
  assign key_out    = buffer;
  assign core_start = go_crypt;
  assign core_mode  = (cmd == CMD_DEC);
  assign core_din   = buffer[63:0];

  // Pemilih byte kirim
  assign tx_fire  = (state == S_TX) && tx_ready && (cnt != TX_LEN);
  assign tx_start = tx_fire;

  always_comb begin
    case (cnt)
      4'd0:    tx_data = SOF_RSP;
      4'd1:    tx_data = status;
      4'd10:   tx_data = crc_val[31:24];
      4'd11:   tx_data = crc_val[23:16];
      4'd12:   tx_data = crc_val[15:8];
      4'd13:   tx_data = crc_val[7:0];
      default: tx_data = buffer[63:56];
    endcase
  end

  // Satu modul crc32 dipakai bergantian untuk arah terima dan kirim
  always_comb begin
    if (state == S_TX) begin
      crc_data = tx_data;
      crc_en   = tx_fire && (cnt < 4'd10);
      crc_init = tx_fire && (cnt == 4'd0);
    end else begin
      crc_data = rx_data;
      crc_init = rx_valid && (state == S_IDLE) && (rx_data == SOF_REQ);
      crc_en   = crc_init ||
                 (rx_valid && ((state == S_RX_CMD) || (state == S_RX_DATA)));
    end
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state   <= S_IDLE;
      cmd     <= '0;
      status  <= '0;
      buffer  <= '0;
      crc_rx  <= '0;
      cnt     <= '0;
      crc_err <= 1'b0;
    end else begin
      case (state)
        S_IDLE: begin
          cnt <= '0;
          if (rx_valid && (rx_data == SOF_REQ)) state <= S_RX_CMD;
        end

        S_RX_CMD: if (rx_valid) begin
          cmd   <= rx_data;
          state <= S_RX_DATA;
        end

        S_RX_DATA: if (rx_valid) begin
          buffer <= {buffer[71:0], rx_data};
          if (cnt == (is_key ? 4'd9 : 4'd7)) begin
            cnt   <= '0;
            state <= S_RX_CRC;
          end else cnt <= cnt + 4'd1;
        end

        S_RX_CRC: if (rx_valid) begin
          crc_rx <= {crc_rx[23:0], rx_data};
          if (cnt == 4'd3) begin
            cnt   <= '0;
            state <= S_CHECK;
          end else cnt <= cnt + 4'd1;
        end

        S_CHECK: begin
          crc_err <= !crc_ok;
          status  <= ST_OK;
          if (go_key)        state <= S_KEY;
          else if (go_crypt) state <= S_CRYPT;
          else begin
            status <= !crc_ok ? ST_CRC : (!cmd_known ? ST_CMD : ST_NOKEY);
            state  <= S_ERROR;
          end
        end

        S_KEY: if (key_ready) begin
          buffer <= '0;
          state  <= S_TX;
        end

        S_CRYPT: if (core_done) begin
          buffer <= {16'd0, core_dout};
          state  <= S_TX;
        end

        S_ERROR: begin
          buffer <= '0;
          state  <= S_TX;
        end

        S_TX: if (tx_fire) begin
          cnt <= cnt + 4'd1;
          if ((cnt >= 4'd2) && (cnt <= 4'd9)) buffer <= {buffer[71:0], 8'd0};
        end else if (tx_ready) begin          // byte ke-14 sudah selesai
          state <= S_IDLE;
        end

        default: state <= S_IDLE;
      endcase
    end
  end

  assign busy = (state != S_IDLE);

endmodule
