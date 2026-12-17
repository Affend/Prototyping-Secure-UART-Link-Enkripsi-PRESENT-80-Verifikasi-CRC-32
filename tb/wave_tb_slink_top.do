# Susunan waveform testbench sistem
quietly WaveActivateNextPane {} 0
add wave -divider "LAPTOP"
add wave -radix unsigned    /tb_slink_top/skenario
add wave -radix hexadecimal /tb_slink_top/tx_byte
add wave -radix hexadecimal /tb_slink_top/balasan
add wave -divider "PIN CHIP"
add wave /tb_slink_top/clk
add wave /tb_slink_top/rst_n
add wave /tb_slink_top/uart_rx
add wave /tb_slink_top/uart_tx
add wave /tb_slink_top/busy
add wave /tb_slink_top/key_ready
add wave /tb_slink_top/crc_err
add wave -divider "FRAME CONTROLLER"
add wave /tb_slink_top/dut/u_ctrl/state
add wave -radix hexadecimal /tb_slink_top/dut/u_ctrl/cmd
add wave -radix hexadecimal /tb_slink_top/dut/u_ctrl/status
add wave -radix hexadecimal /tb_slink_top/dut/u_ctrl/crc_rx
add wave -radix hexadecimal /tb_slink_top/dut/u_ctrl/crc_val
add wave -divider "PRESENT CORE"
add wave /tb_slink_top/dut/u_core/start
add wave /tb_slink_top/dut/u_core/mode_q
add wave /tb_slink_top/dut/u_core/state
add wave -radix unsigned    /tb_slink_top/dut/u_core/round
add wave -radix hexadecimal /tb_slink_top/dut/u_core/round_key
add wave -radix hexadecimal /tb_slink_top/dut/u_core/st
add wave /tb_slink_top/dut/u_core/done
configure wave -namecolwidth 190
configure wave -valuecolwidth 190
configure wave -signalnamewidth 1
configure wave -timelineunits us
update
