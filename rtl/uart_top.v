// Top-level UART with TX and RX FIFOs.
// External interface is byte-oriented on the parallel side.
module uart_top #(
    parameter integer CLK_FREQ_HZ = 100_000_000,
    parameter integer BAUD_RATE   = 9_600,
    parameter integer FIFO_DEPTH  = 16
) (
    input  wire       clk,
    input  wire       rst,

    input  wire       tx_write,
    input  wire [7:0] tx_data,
    output wire       tx_full,
    output wire       tx_busy,

    output wire       rx_read,
    output wire [7:0] rx_data,
    output wire       rx_empty,
    output wire       rx_overflow,

    input  wire       uart_rx_pin,
    output wire       uart_tx_pin,

    output wire       framing_error
);
    wire baud_tick;
    wire [7:0] tx_fifo_data;
    wire tx_fifo_empty, tx_fifo_rd;
    wire tx_done;
    wire [7:0] rx_byte;
    wire rx_byte_valid;
    wire tx_fifo_overflow, tx_fifo_underflow;
    wire rx_fifo_full, rx_fifo_overflow_i, rx_fifo_underflow;

    baud_tick_gen #(
        .CLK_FREQ_HZ(CLK_FREQ_HZ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_unit (
        .clk(clk), .rst(rst), .tick(baud_tick)
    );

    sync_fifo #(.DATA_WIDTH(8), .DEPTH(FIFO_DEPTH)) tx_fifo (
        .clk(clk), .rst(rst),
        .wr_en(tx_write), .din(tx_data),
        .rd_en(tx_fifo_rd), .dout(tx_fifo_data),
        .full(tx_full), .empty(tx_fifo_empty),
        .overflow(tx_fifo_overflow), .underflow(tx_fifo_underflow)
    );

    // Pop a byte when the transmitter is idle and data is waiting.
    assign tx_fifo_rd = !tx_fifo_empty && !tx_busy;

    uart_tx transmitter (
        .clk(clk), .rst(rst), .baud_tick(baud_tick),
        .start(tx_fifo_rd), .data_in(tx_fifo_data),
        .tx(uart_tx_pin), .tx_busy(tx_busy), .tx_done(tx_done)
    );

    uart_rx receiver (
        .clk(clk), .rst(rst), .baud_tick(baud_tick),
        .rx(uart_rx_pin), .data_out(rx_byte),
        .data_valid(rx_byte_valid), .framing_error(framing_error)
    );

    sync_fifo #(.DATA_WIDTH(8), .DEPTH(FIFO_DEPTH)) rx_fifo (
        .clk(clk), .rst(rst),
        .wr_en(rx_byte_valid && !rx_fifo_full), .din(rx_byte),
        .rd_en(rx_read), .dout(rx_data),
        .full(rx_fifo_full), .empty(rx_empty),
        .overflow(rx_fifo_overflow_i), .underflow(rx_fifo_underflow)
    );

    assign rx_overflow = rx_fifo_overflow_i;
endmodule
