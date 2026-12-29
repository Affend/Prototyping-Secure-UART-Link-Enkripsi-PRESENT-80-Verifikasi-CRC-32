REM Dipanggil tombol "Compile Testbench" di DESim. Core diambil langsung dari src.
if exist work rmdir /S /Q work
vlib work
vlog -sv -timescale 1ns/1ns ../../../src/present_pkg.sv ../../../src/present_keysched.sv ../../../src/present_core.sv ../../../src/crc32.sv ../../../src/baud_gen.sv ../../../src/uart_rx.sv ../../../src/uart_tx.sv ../../../src/frame_ctrl.sv ../../../src/slink_top.sv ../demo_host.sv ../top.sv
vlog ../tb/tb.v
