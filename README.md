# UART Controller – Verilog RTL Project

A practical, beginner-friendly UART controller project with a clean RTL structure.
The code is intentionally commented in a natural, readable style so you can follow
the design instead of treating it like a black box.

## What is included

- Configurable baud-rate tick generator
- UART transmitter (8 data bits, LSB first)
- UART receiver with a two-flop RX synchronizer and mid-bit sampling
- Simple synchronous FIFO
- Top-level wrapper with TX and RX FIFOs
- Basic simulation testbench
- Nexys A7 XDC starter file

## Default setup

| Setting | Default |
|---|---:|
| Clock | 100 MHz |
| Baud rate | 9600 |
| Data bits | 8 |
| Parity | None |
| Stop bits | 1 |
| FIFO depth | 16 |

**Scope note:** This starter version implements 8-N-1 UART (8 data bits, no parity,
one stop bit). The parity and two-stop-bit options are deliberately left as the
next extension, rather than pretending they are already implemented. The RX block
detects framing errors and the FIFO reports overflow/underflow conditions.

## Folder guide

- `rtl/` – synthesizable Verilog modules
- `tb/` – simulation testbench
- `constraints/` – starter Nexys A7 pin constraints
- `docs/` – architecture and verification notes

## Simulate with Icarus Verilog

From the project folder:

```bash
iverilog -g2012 -o uart_sim \
  rtl/baud_tick_gen.v rtl/sync_fifo.v rtl/uart_tx.v \
  rtl/uart_rx.v rtl/uart_top.v tb/tb_uart_top.v

vvp uart_sim
gtkwave uart_top.vcd
```

The testbench sends a byte through the TX pin and loops it back to RX. It checks
that the received byte matches the transmitted byte.

## Important engineering notes

1. UART is asynchronous. The receiver synchronizes the external RX pin before
   using it in internal logic.
2. The receiver checks the start bit near its midpoint to reject short glitches.
3. The baud generator creates a one-clock-wide timing enable; it does not create
   a separate fabric clock.
4. The FIFO is synchronous and intended for one clock domain. It is not an
   asynchronous clock-domain-crossing FIFO.
5. This is an educational RTL IP starter. Before using it in a real product,
   add parameter/configuration checks, stronger verification, CDC review, lint,
   reset strategy review, timing constraints, and synthesis/STA sign-off.


