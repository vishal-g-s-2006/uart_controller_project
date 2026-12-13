// Generates a one-clock-wide enable pulse at the requested baud rate.
// Keep this as a clock enable; do not use it as a new clock domain.
module baud_tick_gen #(
    parameter integer CLK_FREQ_HZ = 100_000_000,
    parameter integer BAUD_RATE   = 9_600
) (
    input  wire clk,
    input  wire rst,
    output reg  tick
);
    localparam integer DIVISOR = CLK_FREQ_HZ / BAUD_RATE;
    localparam integer COUNT_W = (DIVISOR <= 1) ? 1 : $clog2(DIVISOR);

    reg [COUNT_W-1:0] count;

    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
            tick  <= 1'b0;
        end else if (count == DIVISOR-1) begin
            count <= 0;
            tick  <= 1'b1;
        end else begin
            count <= count + 1'b1;
            tick  <= 1'b0;
        end
    end
endmodule
