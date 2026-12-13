// UART receiver: 8 data bits, no parity, one stop bit (8-N-1).
// The external RX pin is passed through a two-flop synchronizer first.
module uart_rx (
    input  wire       clk,
    input  wire       rst,
    input  wire       baud_tick,
    input  wire       rx,
    output reg  [7:0] data_out,
    output reg        data_valid,
    output reg        framing_error
);
    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg rx_meta, rx_sync;
    reg [1:0] state;
    reg [3:0] sample_count;
    reg [2:0] bit_index;
    reg [7:0] shift_reg;

    // Synchronize the asynchronous serial input to clk.
    always @(posedge clk) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // sample_count is used to locate the middle of the start bit.
    always @(posedge clk) begin
        if (rst) begin
            state         <= IDLE;
            sample_count  <= 0;
            bit_index     <= 0;
            shift_reg     <= 0;
            data_out      <= 0;
            data_valid    <= 1'b0;
            framing_error <= 1'b0;
        end else begin
            data_valid    <= 1'b0;
            framing_error <= 1'b0;

            case (state)
                IDLE: begin
                    sample_count <= 0;
                    if (!rx_sync) begin
                        state <= START;
                        sample_count <= 0;
                    end
                end

                START: if (baud_tick) begin
                    // Wait approximately half a bit, then verify start is still low.
                    if (sample_count == 4'd4) begin
                        if (!rx_sync) begin
                            state <= DATA;
                            sample_count <= 0;
                            bit_index <= 0;
                        end else begin
                            state <= IDLE; // false start / glitch
                        end
                    end else begin
                        sample_count <= sample_count + 1'b1;
                    end
                end

                DATA: if (baud_tick) begin
                    if (sample_count == 4'd9) begin
                        sample_count <= 0;
                        shift_reg <= {rx_sync, shift_reg[7:1]};
                        if (bit_index == 3'd7) begin
                            bit_index <= 0;
                            state <= STOP;
                        end else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end else begin
                        sample_count <= sample_count + 1'b1;
                    end
                end

                STOP: if (baud_tick) begin
                    if (sample_count == 4'd9) begin
                        sample_count <= 0;
                        if (rx_sync) begin
                            data_out <= shift_reg;
                            data_valid <= 1'b1;
                        end else begin
                            framing_error <= 1'b1;
                        end
                        state <= IDLE;
                    end else begin
                        sample_count <= sample_count + 1'b1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
