// uart_tx.sv : pengirim UART 8N1. Semua perubahan tx jatuh tepat pada tick16.
module uart_tx (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       tick16,
  input  logic       start,
  input  logic [7:0] data,
  output logic       tx,
  output logic       ready      // 1 = siap menerima byte baru
);

  typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_t;
  state_t     state;
  logic [3:0] tcnt;
  logic [2:0] bcnt;
  logic [7:0] sh;

  assign ready = (state == IDLE);

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state <= IDLE;
      tx    <= 1'b1;
      tcnt  <= '0;
      bcnt  <= '0;
      sh    <= '0;
    end else if (state == IDLE) begin
      if (start) begin
        sh    <= data;
        tcnt  <= '0;
        bcnt  <= '0;
        state <= START;
      end
    end else if (tick16) begin
      tcnt <= tcnt + 4'd1;
      case (state)
        START: begin
          tx <= 1'b0;
          if (tcnt == 4'd15) state <= DATA;
        end
        DATA: begin
          tx <= sh[0];
          if (tcnt == 4'd15) begin
            sh   <= {1'b0, sh[7:1]};
            bcnt <= bcnt + 3'd1;
            if (bcnt == 3'd7) state <= STOP;
          end
        end
        default: begin                        // STOP
          tx <= 1'b1;
          if (tcnt == 4'd15) state <= IDLE;
        end
      endcase
    end
  end

endmodule
