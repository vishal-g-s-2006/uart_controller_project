`timescale 1ns/1ps

module tb_uart_top;
    // A smaller clock/baud pair keeps the simulation quick.
    localparam CLK_FREQ = 1_000_000;
    localparam BAUD     = 10_000;

    reg clk = 0;
    reg rst = 1;
    reg tx_write = 0;
    reg [7:0] tx_data = 0;
    reg rx_read = 0;
    wire tx_full, tx_busy;
    wire [7:0] rx_data;
    wire rx_empty, rx_overflow;
    wire uart_tx_pin;
    wire framing_error;

    always #500 clk = ~clk; // 1 MHz clock

    uart_top #(
        .CLK_FREQ_HZ(CLK_FREQ),
        .BAUD_RATE(BAUD),
        .FIFO_DEPTH(16)
    ) dut (
        .clk(clk), .rst(rst),
        .tx_write(tx_write), .tx_data(tx_data),
        .tx_full(tx_full), .tx_busy(tx_busy),
        .rx_read(rx_read), .rx_data(rx_data), .rx_empty(rx_empty),
        .rx_overflow(rx_overflow),
        .uart_rx_pin(uart_tx_pin), // loop TX back into RX
        .uart_tx_pin(uart_tx_pin),
        .framing_error(framing_error)
    );

    initial begin
        $dumpfile("uart_top.vcd");
        $dumpvars(0, tb_uart_top);

        repeat (5) @(posedge clk);
        rst <= 0;

        // Queue one byte for transmission.
        @(posedge clk);
        tx_data <= 8'hA5;
        tx_write <= 1;
        @(posedge clk);
        tx_write <= 0;

        // Wait for the looped-back byte to reach the RX FIFO.
        wait (!rx_empty);
        repeat (2) @(posedge clk);
        rx_read <= 1;
        @(posedge clk);
        rx_read <= 0;
        @(posedge clk);

        if (rx_data !== 8'hA5) begin
            $display("FAIL: expected A5, received %h", rx_data);
            $finish;
        end

        $display("PASS: UART loopback received %h", rx_data);
        $finish;
    end

    initial begin
        #20_000_000;
        $display("TIMEOUT: test did not finish");
        $finish;
    end
endmodule
