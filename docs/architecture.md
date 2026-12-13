# Architecture Notes

## Data path

TX path:

`Host byte -> TX FIFO -> UART TX FSM -> uart_tx_pin`

RX path:

`uart_rx_pin -> 2-flop synchronizer -> UART RX FSM -> RX FIFO -> Host byte`

## UART frame used in this starter

`Idle(1) | Start(0) | D0 D1 D2 D3 D4 D5 D6 D7 | Stop(1)`

The least-significant data bit is transmitted first.

## Main design choices

- One shared baud tick is used by TX and RX.
- The baud tick is a clock enable, not a generated clock.
- RX input is synchronized before state-machine processing.
- FIFO read and write pointers wrap at the configured depth.
- TX and RX are independent, allowing full-duplex operation.

## Review questions

1. Why does the receiver sample near the centre of each bit?
2. Why is the RX pin synchronized?
3. What should happen when a FIFO is full and a write is requested?
4. How would you extend the frame for parity and two stop bits?
5. What changes are needed to support a FIFO depth that is not a power of two?
