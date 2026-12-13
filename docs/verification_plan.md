# Verification Plan

## Basic tests

- Reset: TX output should return to idle HIGH.
- TX loopback: transmit 0x00, 0x55, 0xA5 and 0xFF; check received bytes.
- Back-to-back bytes: queue multiple bytes and verify order.
- RX framing error: force the stop bit LOW and check framing_error.
- FIFO full: write beyond the FIFO capacity and observe overflow.
- FIFO empty: request a read while empty and observe underflow.

## Waveforms to inspect

- `baud_tick`
- `uart_tx_pin`
- synchronized RX signal (inside receiver)
- TX/RX FSM state
- FIFO full/empty flags
- `data_valid`
- `framing_error`

## Before calling the design complete

- Run lint and resolve warnings.
- Simulate reset and corner cases.
- Check inferred hardware and synthesis reports.
- Review timing constraints and clock frequency.
- Test on FPGA hardware using a USB-to-UART adapter or a second UART device.
