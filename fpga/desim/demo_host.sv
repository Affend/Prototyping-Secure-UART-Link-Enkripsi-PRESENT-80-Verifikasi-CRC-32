// demo_host.sv : pengganti laptop untuk demo di DESim atau di papan.
// Menyusun frame permintaan, menghitung CRC-nya, mengirim lewat UART, lalu
// memeriksa CRC balasan. UART dan CRC memakai modul yang sama dengan core.
module demo_host #(
  parameter int CLK_HZ = 50_000_000,
  parameter int BAUD   = 115_200
)(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        kirim,        // pulsa 1 clock
  input  logic [2:0]  perintah,
  input  logic        resmi,        // 1 = test vector resmi PRESENT-80
  input  logic        rusak,        // 1 = balik satu bit setelah CRC dihitung
  input  logic        ubah,         // 1 = balik satu bit data sebelum CRC dihitung
  output logic        uart_tx,
  input  logic        uart_rx,
  output logic        terkirim,     // sudah pernah mengirim sejak reset
  output logic        selesai,      // balasan lengkap diterima
  output logic        balasan_ok,   // SOF dan CRC balasan cocok
  output logic        putus,        // waktu habis atau balasan rusak
  output logic [7:0]  cmd,
  output logic [7:0]  status,
  output logic [63:0] payload
);

  localparam logic [7:0]  SOF_REQ = 8'hA5, SOF_RSP = 8'h5A;
  localparam logic [7:0]  CMD_ENC = 8'h01, CMD_DEC = 8'h02, CMD_KEY = 8'h03;
  localparam logic [79:0] KUNCI   = 80'h00112233445566778899;
  localparam logic [63:0] DATA    = "KLMB=40%";
  localparam logic [63:0] UBAH    = 64'h0000_0000_0001_0000;     // '4' menjadi '5'
  localparam int          BATAS   = 100 * (CLK_HZ / BAUD);       // 10 byte tanpa balasan
  localparam int          WB      = $clog2(BATAS + 1);

  typedef enum logic [1:0] {H_IDLE, H_KIRIM, H_TERIMA} state_t;
  state_t        state;
  logic [4:0]    cnt, n_crc;        // nomor byte, dan nomor byte CRC pertama
  logic [79:0]   data;              // payload yang belum dikirim, rata kiri
  logic [63:0]   sandi;             // hasil enkripsi terakhir, bahan dekripsi
  logic [23:0]   crc_rx;
  logic          rusak_q, sof_ok;
  logic [WB-1:0] diam;

  logic          tick16, tx_ready, tx_fire, rx_valid, crc_en;
  logic [7:0]    tx_benar, tx_kabel, rx_data;
  logic [31:0]   crc;
  logic          crc_cocok;

  baud_gen #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_baud (.clk, .rst_n, .tick16);
  uart_tx u_tx (.clk, .rst_n, .tick16, .start(tx_fire), .data(tx_kabel),
                .tx(uart_tx), .ready(tx_ready));
  uart_rx u_rx (.clk, .rst_n, .tick16, .rx(uart_rx), .data(rx_data), .valid(rx_valid));
  crc32   u_crc (.clk, .rst_n, .init(crc_en && (cnt == '0)), .en(crc_en),
                 .data((state == H_KIRIM) ? tx_benar : rx_data), .crc);

  assign n_crc   = (cmd == CMD_KEY) ? 5'd12 : 5'd10;             // SOF + CMD + 10 atau 8 byte
  assign tx_fire = (state == H_KIRIM) && tx_ready && (cnt != n_crc + 5'd4);
  assign crc_en  = (tx_fire && (cnt < n_crc)) ||
                   ((state == H_TERIMA) && rx_valid && (cnt < 5'd10));

  // Byte yang benar masuk ke CRC. Bit yang dirusak hanya terjadi di kabel.
  always_comb begin
    if      (cnt == 5'd0)         tx_benar = SOF_REQ;
    else if (cnt == 5'd1)         tx_benar = cmd;
    else if (cnt < n_crc)         tx_benar = data[79:72];
    else if (cnt == n_crc)        tx_benar = crc[31:24];
    else if (cnt == n_crc + 5'd1) tx_benar = crc[23:16];
    else if (cnt == n_crc + 5'd2) tx_benar = crc[15:8];
    else                          tx_benar = crc[7:0];
  end
  assign tx_kabel  = tx_benar ^ {7'd0, rusak_q && (cnt == 5'd7)};
  assign crc_cocok = sof_ok && ({crc_rx, rx_data} == crc);

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      state      <= H_IDLE;
      cnt        <= '0;
      data       <= '0;
      sandi      <= '0;
      crc_rx     <= '0;
      rusak_q    <= 1'b0;
      sof_ok     <= 1'b0;
      diam       <= '0;
      terkirim   <= 1'b0;
      selesai    <= 1'b0;
      balasan_ok <= 1'b0;
      putus      <= 1'b0;
      cmd        <= '0;
      status     <= '0;
      payload    <= '0;
    end else begin
      case (state)
        H_IDLE: if (kirim) begin
          cmd        <= {5'd0, perintah};
          rusak_q    <= rusak;
          cnt        <= '0;
          terkirim   <= 1'b1;
          selesai    <= 1'b0;
          balasan_ok <= 1'b0;
          putus      <= 1'b0;
          payload    <= '0;
          state      <= H_KIRIM;
          if      ({5'd0, perintah} == CMD_KEY) data <= resmi ? '1 : KUNCI;
          else if ({5'd0, perintah} == CMD_DEC) data <= {sandi, 16'd0};
          else if (resmi)                       data <= '0;
          else                                  data <= {DATA ^ (ubah ? UBAH : 64'd0), 16'd0};
        end

        H_KIRIM: begin
          if (tx_fire) begin
            cnt <= cnt + 5'd1;
            if ((cnt >= 5'd2) && (cnt < n_crc)) data <= {data[71:0], 8'd0};
          end else if (tx_ready) begin
            cnt   <= '0;
            diam  <= '0;
            state <= H_TERIMA;
          end
        end

        H_TERIMA: begin
          diam <= diam + 1'b1;
          if (rx_valid) begin
            diam <= '0;
            cnt  <= cnt + 5'd1;
            if      (cnt == 5'd0) sof_ok  <= (rx_data == SOF_RSP);
            else if (cnt == 5'd1) status  <= rx_data;
            else if (cnt < 5'd10) payload <= {payload[55:0], rx_data};
            else                  crc_rx  <= {crc_rx[15:0], rx_data};
            if (cnt == 5'd13) begin
              selesai    <= 1'b1;
              balasan_ok <= crc_cocok;
              putus      <= !crc_cocok;
              state      <= H_IDLE;
              if (crc_cocok && (cmd == CMD_ENC) && (status == 8'h00)) sandi <= payload;
            end
          end else if (diam == WB'(BATAS)) begin
            putus <= 1'b1;
            state <= H_IDLE;
          end
        end

        default: state <= H_IDLE;
      endcase
    end
  end

endmodule
