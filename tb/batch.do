# batch.do : jalankan keempat testbench dalam mode batch lalu keluar.
#   vsim -c -l transcript.make -do batch.do < /dev/null
# onerror hanya berlaku di dalam DO file, jadi diletakkan di sini, bukan di
# argumen -do. run_all.do dibiarkan tanpa quit agar tetap bisa dipakai di GUI.
onerror {quit -f -code 1}
do run_all.do
quit -f
