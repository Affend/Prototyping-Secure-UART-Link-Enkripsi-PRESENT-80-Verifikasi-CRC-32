# Secure UART Link

This repository contains an educational FPGA implementation of a UART link with PRESENT-80
encryption/decryption and CRC-32 protected frames. The RTL top is `slink_top`.

## Interface

The serial link uses 8N1 at 115200 baud with a default 50 MHz clock. Requests are sent
most-significant byte first:

`A5 | command | payload | CRC-32`

Commands `01` and `02` encrypt or decrypt an 8-byte block. Command `03` loads a 10-byte key.
The CRC covers the start byte, command, and payload and is transmitted most-significant byte first.
Responses are 14 bytes: `5A | status | 8-byte payload | CRC-32`.

| Status | Meaning |
|---|---|
| `00` | Success |
| `E1` | CRC mismatch |
| `E2` | Unknown command |
| `E3` | Key not loaded |

## Verification

`tb/` contains unit benches and a serial-level end-to-end bench. Run `make test` with Questa
available on `PATH`; see [the test instructions](../tb/README.md). The Quartus project and FPGA
target are documented in [fpga/](../fpga/README.md). Baseline results from 17 December 2026 are
recorded in [fase0_hasil.md](fase0_hasil.md). The SKY130 layout results are in
[analisis_librelane.md](analisis_librelane.md).
