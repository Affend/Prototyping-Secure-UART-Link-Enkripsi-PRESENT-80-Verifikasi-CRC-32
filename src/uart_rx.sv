// uart_rx.sv : penerima UART 8N1, oversampling 16x, sinkronisasi 2 flip-flop.
module uart_rx (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       tick16,
  input  logic       rx,
  output logic [7:0] data,
  output logic       valid      // pulsa 1 clock saat byte lengkap
);

  typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_t;
  state_t     state;
  logic       rx_meta, rx_s, rx_prev;
  logic [3:0] tcnt;
  logic [2:0] bcnt;

  always_ff @(posedge clk) begin
    if (!rst_n) {rx_prev, rx_s, rx_meta} <= 3'b111;
    else        {rx_prev, rx_s, rx_meta} <= {rx_s, rx_meta, rx};
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state <= IDLE;
      tcnt  <= '0;
      bcnt  <= '0;
      data  <= '0;
      valid <= 1'b0;
    end else begin
      valid <= 1'b0;
      case (state)
        IDLE: if (rx_prev && !rx_s) begin     // tepi turun = start bit
          tcnt  <= '0;
          state <= START;
        end
        START: if (tick16) begin              // cek lagi di tengah start bit
          if (tcnt == 4'd7) begin
            tcnt  <= '0;
            bcnt  <= '0;
            if (rx_s) state <= IDLE;
            else      state <= DATA;
          end else tcnt <= tcnt + 4'd1;
        end
        DATA: if (tick16) begin               // ambil di tengah bit, LSB dulu
          tcnt <= tcnt + 4'd1;
          if (tcnt == 4'd15) begin
            data <= {rx_s, data[7:1]};
            bcnt <= bcnt + 3'd1;
            if (bcnt == 3'd7) state <= STOP;
          end
        end
        default: if (tick16) begin            // STOP
          tcnt <= tcnt + 4'd1;
          if (tcnt == 4'd15) begin
            valid <= rx_s;                    // stop bit salah: byte dibuang
            state <= IDLE;
          end
        end
      endcase
    end
  end

endmodule
