# cek.do : periksa wrapper DESim secara otomatis, tanpa GUI.
#   vsim -c -do cek.do
onerror {quit -f -code 1}
if {![file exists work_cek]} { vlib work_cek }
vlog -sv -work work_cek -timescale 1ns/1ns \
  ../../../src/present_pkg.sv ../../../src/present_keysched.sv ../../../src/present_core.sv \
  ../../../src/crc32.sv ../../../src/baud_gen.sv ../../../src/uart_rx.sv ../../../src/uart_tx.sv \
  ../../../src/frame_ctrl.sv ../../../src/slink_top.sv \
  ../demo_host.sv ../top.sv ../../../tb/golden_pkg.sv ../tb/tb_cek.sv
vsim -onfinish stop -voptargs=+acc work_cek.tb_cek
run -all
quit -f
