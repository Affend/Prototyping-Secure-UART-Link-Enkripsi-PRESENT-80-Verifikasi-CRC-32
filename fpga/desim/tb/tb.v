// Penghubung antara simulator dan GUI DESim, diadaptasi dari demo DESim.
// Copyright (c) 2020 FPGAcademy, lisensi MIT: https://github.com/fpgacademy/DESim
// Perubahan: port DUT disesuaikan dengan wrapper Secure UART Link.

`timescale 1ns / 1ns
`default_nettype none

module tb();

    reg CLOCK_50 = 0;   // clock 50 MHz
    reg [3:0] KEY = 0;  // tombol
    reg [9:0] SW = 0;   // saklar
    wire [47:0] HEX;    // enam 7-segmen
    wire [9:0] LEDR;    // LED

    // Perangkat DESim lain yang tidak dipakai, tetapi wajib ada di $sim_fpga
    reg key_action = 0;
    reg [7:0] scan_code = 0;
    wire [2:0] ps2_lock_control;
    wire [7:0] VGA_X;
    wire [6:0] VGA_Y;
    wire [23:0] VGA_COLOR;
    wire plot;
    wire [31:0] GPIO;

    initial $sim_fpga(CLOCK_50, SW, KEY, LEDR, HEX, key_action, scan_code,
                      ps2_lock_control, VGA_X, VGA_Y, VGA_COLOR, plot, GPIO);

    wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

    always #10
        CLOCK_50 <= ~CLOCK_50;

    assign HEX[47:40] = {1'b0, HEX0};
    assign HEX[39:32] = {1'b0, HEX1};
    assign HEX[31:24] = {1'b0, HEX2};
    assign HEX[23:16] = {1'b0, HEX3};
    assign HEX[15: 8] = {1'b0, HEX4};
    assign HEX[ 7: 0] = {1'b0, HEX5};

    top DUT (CLOCK_50, KEY, SW, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, LEDR);

endmodule

`default_nettype wire
