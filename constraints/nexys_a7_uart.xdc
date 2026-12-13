## Nexys A7 starter constraints – verify package pins against your board revision
## and the official Digilent master XDC before programming the FPGA.

## 100 MHz clock
#set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports clk]
#create_clock -add -name sys_clk_pin -period 10.000 [get_ports clk]

## Example UART pins are intentionally left commented.
## Uncomment only after checking the official Nexys A7 master XDC.
## set_property -dict { PACKAGE_PIN ... IOSTANDARD LVCMOS33 } [get_ports uart_rx_pin]
## set_property -dict { PACKAGE_PIN ... IOSTANDARD LVCMOS33 } [get_ports uart_tx_pin]
