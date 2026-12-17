.PHONY: test

test:
	cd tb && vsim -c -do run_all.do
