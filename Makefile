.PHONY: test

TB  := tb_crc32 tb_present_core tb_uart tb_slink_top
LOG := tb/transcript.make

# tb/batch.do menjalankan run_all.do lalu quit, dan keluar dengan kode 1 kalau ada
# error. stdin dari /dev/null mencegah vsim menunggu input di prompt.
# Lulus hanya kalau tidak ada "[FAIL]" dan keempat baris "[PASS] tb_...:" muncul.
test:
	cd tb && vsim -c -l transcript.make -do batch.do < /dev/null
	@if grep -q '\[FAIL\]' $(LOG); then echo "GAGAL: ada [FAIL] di $(LOG)"; exit 1; fi
	@for t in $(TB); do \
	  grep -q "\[PASS\] $$t:" $(LOG) || { echo "GAGAL: $$t tidak melaporkan PASS (lihat $(LOG))"; exit 1; }; \
	done
	@echo "LULUS: keempat testbench PASS (log: $(LOG))"
