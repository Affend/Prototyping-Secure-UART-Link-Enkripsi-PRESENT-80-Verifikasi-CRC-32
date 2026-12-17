// present_core.sv : PRESENT-80 round-based, enkripsi dan dekripsi satu core.
// 31 clock ROUND + 1 clock FINAL = 32 clock per blok.
module present_core
(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        key_load,
  input  logic [79:0] key_in,
  input  logic        start,
  input  logic        mode,       // 0 = enkripsi, 1 = dekripsi
  input  logic [63:0] data_in,
  output logic [63:0] data_out,
  output logic        key_ready,
  output logic        done        // pulsa 1 clock, data_out valid
);

  typedef enum logic [1:0] {IDLE, ROUND, FINAL, DONE} state_t;
  state_t      state;
  logic [63:0] st;          // register state 64 bit
  logic [4:0]  round;       // enkripsi 1..31, dekripsi 31..1
  logic        mode_q;
  logic [63:0] round_key, st_xor, st_enc, st_dec;
  logic        accept, last_round;

  assign accept     = (state == IDLE) && start && key_ready && !key_load;
  assign last_round = mode_q ? (round == 5'd1) : (round == 5'd31);

  present_keysched u_key (
    .clk, .rst_n, .key_load, .key_in,
    .init (accept),
    .step (state == ROUND),
    .mode (accept ? mode : mode_q),
    .round, .round_key, .key_ready
  );

  // Datapath: satu XOR kunci dipakai bersama oleh dua arah
  assign st_xor = st ^ round_key;
  assign st_enc = present_pkg::p_layer(present_pkg::sbox_layer(st_xor));
  assign st_dec = present_pkg::inv_sbox_layer(present_pkg::inv_p_layer(st_xor));

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state  <= IDLE;
      st     <= '0;
      round  <= 5'd1;
      mode_q <= 1'b0;
    end else begin
      case (state)
        IDLE: if (accept) begin
          st     <= data_in;
          mode_q <= mode;
          round  <= mode ? 5'd31 : 5'd1;
          state  <= ROUND;
        end
        ROUND: begin
          st <= mode_q ? st_dec : st_enc;
          if (last_round) state <= FINAL;
          else            round <= mode_q ? round - 5'd1 : round + 5'd1;
        end
        FINAL: begin
          st    <= st_xor;
          state <= DONE;
        end
        default: state <= IDLE;   // DONE
      endcase
    end
  end

  assign data_out = st;
  assign done     = (state == DONE);

endmodule
