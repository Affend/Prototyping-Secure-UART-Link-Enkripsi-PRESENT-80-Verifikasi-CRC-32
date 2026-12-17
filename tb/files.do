# files.do : kompilasi semua sumber. Package harus paling awal.
if {![file exists work]} { vlib work }
vlog -sv -work work \
  ../src/present_pkg.sv ../src/present_keysched.sv ../src/present_core.sv \
  ../src/crc32.sv ../src/baud_gen.sv ../src/uart_rx.sv ../src/uart_tx.sv \
  ../src/frame_ctrl.sv ../src/slink_top.sv \
  golden_pkg.sv tb_crc32.sv tb_present_core.sv tb_uart.sv tb_slink_top.sv
