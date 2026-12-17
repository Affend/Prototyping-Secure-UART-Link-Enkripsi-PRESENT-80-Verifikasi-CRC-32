// present_keysched.sv : penyimpan kunci dan pembaruan kunci ronde dua arah.
// Saat kunci dimuat, key schedule dijalankan maju 31 clock untuk mendapat
// kunci ronde ke-32 yang dipakai sebagai titik awal dekripsi.
module present_keysched
(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        key_load,   // pulsa: muat key_in
  input  logic [79:0] key_in,
  input  logic        init,       // pulsa: siapkan kunci ronde pertama
  input  logic        step,       // majukan satu ronde
  input  logic        mode,       // 0 = enkripsi, 1 = dekripsi
  input  logic [4:0]  round,      // nomor ronde dari present_core
  output logic [63:0] round_key,
  output logic        key_ready
);

  typedef enum logic [1:0] {IDLE, EXPAND, READY} state_t;
  state_t      state;
  logic [4:0]  cnt;
  logic [79:0] key_master;   // kunci asli (kunci ronde 1)
  logic [79:0] key_dec;      // kunci ronde 32, awal dekripsi
  logic [79:0] key_work;     // kunci ronde yang sedang dipakai
  logic [79:0] key_fwd;

  assign key_fwd   = present_pkg::key_forward(key_work, (state == EXPAND) ? cnt : round);
  assign round_key = key_work[79:16];
  assign key_ready = (state == READY);

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state      <= IDLE;
      cnt        <= 5'd1;
      key_master <= '0;
      key_dec    <= '0;
      key_work   <= '0;
    end else if (key_load) begin
      state      <= EXPAND;
      cnt        <= 5'd1;
      key_master <= key_in;
      key_work   <= key_in;
    end else begin
      case (state)
        EXPAND: begin
          key_work <= key_fwd;
          cnt      <= cnt + 5'd1;
          if (cnt == 5'd31) begin
            key_dec <= key_fwd;
            state   <= READY;
          end
        end
        READY: begin
          if (init)      key_work <= mode ? key_dec : key_master;
          else if (step) key_work <= mode ? present_pkg::key_backward(key_work, round) : key_fwd;
        end
        default: state <= IDLE;
      endcase
    end
  end

endmodule
