// present_pkg.sv : fungsi kombinasional PRESENT-80 yang dipakai bersama
// oleh present_core dan present_keysched. Harus dikompilasi paling awal.
package present_pkg;

  // S-box 4 bit (CHES 2007)
  function automatic logic [3:0] sbox(input logic [3:0] x);
    case (x)
      4'h0: sbox = 4'hC;  4'h1: sbox = 4'h5;  4'h2: sbox = 4'h6;  4'h3: sbox = 4'hB;
      4'h4: sbox = 4'h9;  4'h5: sbox = 4'h0;  4'h6: sbox = 4'hA;  4'h7: sbox = 4'hD;
      4'h8: sbox = 4'h3;  4'h9: sbox = 4'hE;  4'hA: sbox = 4'hF;  4'hB: sbox = 4'h8;
      4'hC: sbox = 4'h4;  4'hD: sbox = 4'h7;  4'hE: sbox = 4'h1;  default: sbox = 4'h2;
    endcase
  endfunction

  // S-box invers
  function automatic logic [3:0] inv_sbox(input logic [3:0] x);
    case (x)
      4'h0: inv_sbox = 4'h5;  4'h1: inv_sbox = 4'hE;  4'h2: inv_sbox = 4'hF;  4'h3: inv_sbox = 4'h8;
      4'h4: inv_sbox = 4'hC;  4'h5: inv_sbox = 4'h1;  4'h6: inv_sbox = 4'h2;  4'h7: inv_sbox = 4'hD;
      4'h8: inv_sbox = 4'hB;  4'h9: inv_sbox = 4'h4;  4'hA: inv_sbox = 4'h6;  4'hB: inv_sbox = 4'h3;
      4'hC: inv_sbox = 4'h0;  4'hD: inv_sbox = 4'h7;  4'hE: inv_sbox = 4'h9;  default: inv_sbox = 4'hA;
    endcase
  endfunction

  // 16 S-box paralel
  function automatic logic [63:0] sbox_layer(input logic [63:0] s);
    for (int i = 0; i < 16; i++) sbox_layer[4*i +: 4] = sbox(s[4*i +: 4]);
  endfunction

  function automatic logic [63:0] inv_sbox_layer(input logic [63:0] s);
    for (int i = 0; i < 16; i++) inv_sbox_layer[4*i +: 4] = inv_sbox(s[4*i +: 4]);
  endfunction

  // pLayer: bit i pindah ke posisi 16*i mod 63, bit 63 tetap
  function automatic logic [63:0] p_layer(input logic [63:0] s);
    for (int i = 0; i < 63; i++) p_layer[(16*i) % 63] = s[i];
    p_layer[63] = s[63];
  endfunction

  function automatic logic [63:0] inv_p_layer(input logic [63:0] s);
    for (int i = 0; i < 63; i++) inv_p_layer[i] = s[(16*i) % 63];
    inv_p_layer[63] = s[63];
  endfunction

  // Key schedule maju: rotasi kiri 61, S-box 4 bit teratas, XOR nomor ronde
  function automatic logic [79:0] key_forward(input logic [79:0] k, input logic [4:0] rnd);
    logic [79:0] r;
    r = {k[18:0], k[79:19]};
    key_forward = {sbox(r[79:76]), r[75:20], r[19:15] ^ rnd, r[14:0]};
  endfunction

  // Key schedule mundur: XOR nomor ronde, S-box invers, rotasi kanan 61
  function automatic logic [79:0] key_backward(input logic [79:0] k, input logic [4:0] rnd);
    logic [79:0] r;
    r = {inv_sbox(k[79:76]), k[75:20], k[19:15] ^ rnd, k[14:0]};
    key_backward = {r[60:0], r[79:61]};
  endfunction

endpackage
