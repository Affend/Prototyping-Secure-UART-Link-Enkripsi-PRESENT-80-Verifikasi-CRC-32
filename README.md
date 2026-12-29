# Secure UART Link

An educational FPGA Secure UART Link using PRESENT-80 for 64-bit block encryption/decryption
and CRC-32 for request/response integrity. The RTL top level is `slink_top`.

## Repository Layout

- `src/`: synthesizable SystemVerilog modules.
- `tb/`: Questa testbenches, simulator scripts, and Python golden model.
- `fpga/`: Quartus Prime project for Cyclone 10 GX.
- `fpga/desim/`: board wrapper and [DESim](fpga/desim/README.md) project for a live demo without a board.
- `docs/`: protocol and project notes.
- `librelane/`: LibreLane configuration and latest run, taking the same RTL to GDSII on SKY130.
  Results are analyzed in [docs/analisis_librelane.md](docs/analisis_librelane.md).

## Verify

Install Questa/ModelSim, make `vsim` available on `PATH`, and run this from `tb/`:

```sh
vsim -c -do run_all.do
```

If GNU Make is installed, `make test` from the repository root runs the same suite in batch
mode, exits non-zero unless all four benches report PASS, and keeps the log in
`tb/transcript.make`. Open
`fpga/slink_top.qpf` in Quartus Prime to build the FPGA project. See
[the protocol and verification notes](docs/README.md).