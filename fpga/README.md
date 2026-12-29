# Quartus FPGA Project

Open `slink_top.qpf` in Quartus Prime. The project targets Cyclone 10 GX
(`10CX220YF780I5G`) and uses `../src/` for the SystemVerilog sources.

The top-level module is `slink_top`; its defaults are a 50 MHz clock and 115200 baud.
Quartus build products are written under `output_files/` and are intentionally excluded from Git.

The design is not programmed onto a board. The live demo runs in the DESim board emulator through
the wrapper in [`desim/`](desim/README.md). The Quartus build of the bare core is used for resource
and timing results, so the project has no pin assignments. The pin-related critical warnings and the
missing `.sof` are expected.
