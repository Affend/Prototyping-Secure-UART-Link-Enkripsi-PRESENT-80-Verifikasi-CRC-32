# run_all.do : jalankan keempat testbench tanpa waveform.
onbreak {resume}
catch { quit -sim }
do files.do
foreach tb {tb_crc32 tb_present_core tb_uart tb_slink_top} {
  vsim -onfinish stop work.$tb
  run -all
  quit -sim
}
echo "Selesai. Cari empat baris PASS tb_... di Transcript."
