# Target 50 MHz (periode 20 ns) sesuai Tabel 9
create_clock -name clk -period 20.000 [get_ports clk]
derive_clock_uncertainty
# Sinyal lambat/asinkron terhadap clk
set_false_path -from [get_ports {uart_rx rst_n}]
set_false_path -to   [get_ports {uart_tx busy key_ready crc_err}]
