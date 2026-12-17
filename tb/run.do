# run.do : jalankan satu testbench lengkap dengan waveform.
#   do run.do                    -> testbench sistem (tb_slink_top)
#   do run.do tb_present_core    -> testbench lain
onbreak {resume}
set tb tb_slink_top
if {$argc > 0} { set tb $1 }
catch { quit -sim }
do files.do
vsim -onfinish stop -voptargs=+acc work.$tb
if {[file exists wave_$tb.do]} { do wave_$tb.do } else { add wave -radix hexadecimal /$tb/* }
run -all
wave zoom full
