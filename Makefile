.PHONY: test

TB  := tb_crc32 tb_present_core tb_uart tb_slink_top
LOG := tb/transcript.make

# vsim -c tidak keluar sendiri setelah run_all.do selesai, jadi quit -f ditambahkan
# di sini (run_all.do sendiri dibiarkan tanpa quit agar tetap bisa dipakai di GUI).
# onerror menghentikan vsim dengan kode 1 kalau kompilasi atau simulasi error, dan
# stdin dari /dev/null mencegah vsim menunggu input di prompt.
# Lulus hanya kalau tidak ada "[FAIL]" dan keempat baris "[PASS] tb_...:" muncul.
test:
	cd tb && vsim -c -l transcript.make -do "onerror {quit -f -code 1}; do run_all.do; quit -f" < /dev/null
	@if grep -q '\[FAIL\]' $(LOG); then echo "GAGAL: ada [FAIL] di $(LOG)"; exit 1; fi
	@for t in $(TB); do \
	  grep -q "\[PASS\] $$t:" $(LOG) || { echo "GAGAL: $$t tidak melaporkan PASS (lihat $(LOG))"; exit 1; }; \
	done
	@echo "LULUS: keempat testbench PASS (log: $(LOG))"
