# Susunan waveform present_core: 31 clock ROUND + 1 clock FINAL
quietly WaveActivateNextPane {} 0
add wave /tb_present_core/clk
add wave /tb_present_core/key_load
add wave -radix hexadecimal /tb_present_core/key_in
add wave /tb_present_core/key_ready
add wave /tb_present_core/start
add wave /tb_present_core/mode
add wave -radix hexadecimal /tb_present_core/data_in
add wave /tb_present_core/dut/state
add wave -radix unsigned    /tb_present_core/dut/round
add wave -radix hexadecimal /tb_present_core/dut/round_key
add wave -radix hexadecimal /tb_present_core/dut/st
add wave /tb_present_core/done
add wave -radix hexadecimal /tb_present_core/data_out
configure wave -namecolwidth 170
configure wave -valuecolwidth 190
configure wave -signalnamewidth 1
update
