# Simulation

The benches cover CRC-32, PRESENT-80, UART loopback, and complete request/response transactions.
Questa/ModelSim is required. Run `vsim -c -do run_all.do` from this directory. With GNU Make,
`make test` from the repository root runs the same benches, exits by itself, and fails unless
all four report PASS (log: `tb/transcript.make`). `run.do` runs one selected bench with waveforms.

`golden_model.py` verifies standard PRESENT/CRC vectors and regenerates `golden_pkg.sv`.
Run it from the repository root with `python tb/golden_model.py`.
