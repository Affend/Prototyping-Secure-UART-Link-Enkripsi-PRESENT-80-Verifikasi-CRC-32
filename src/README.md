# RTL Sources

`slink_top` is the project top level. Compile `present_pkg.sv` before the modules that import it.

- `present_core.sv`, `present_keysched.sv`, `present_pkg.sv`: PRESENT-80 block cipher.
- `crc32.sv`: frame CRC generator/checker.
- `baud_gen.sv`, `uart_rx.sv`, `uart_tx.sv`: UART timing and serial I/O.
- `frame_ctrl.sv`: request parsing, CRC validation, command dispatch, and response framing.
- `slink_top.sv`: connects the UART, frame controller, CRC, and cipher.
