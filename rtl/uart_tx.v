// UART transmitter: 8 data bits, no parity, one stop bit (8-N-1).
// tx_busy stays high for the complete frame.
module uart_tx (
    input  wire       clk,
    input  wire       rst,
    input  wire       baud_tick,
    input  wire       start,
    input  wire [7:0] data_in,
    output reg        tx,
    output reg        tx_busy,
    output reg        tx_done
);
    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_index;

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            shift_reg <= 0;
            bit_index <= 0;
            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            tx_done   <= 1'b0;
        end else begin
            tx_done <= 1'b0;

            case (state)
                IDLE: begin
                    tx      <= 1'b1;
                    tx_busy <= 1'b0;
                    if (start) begin
                        shift_reg <= data_in;
                        tx_busy   <= 1'b1;
                        state     <= START;
                    end
                end

                START: if (baud_tick) begin
                    tx    <= 1'b0;
                    state <= DATA;
                end

                DATA: if (baud_tick) begin
                    tx <= shift_reg[0];
                    shift_reg <= {1'b0, shift_reg[7:1]};
                    if (bit_index == 3'd7) begin
                        bit_index <= 0;
                        state <= STOP;
                    end else begin
                        bit_index <= bit_index + 1'b1;
                    end
                end

                STOP: if (baud_tick) begin
                    tx      <= 1'b1;
                    tx_done <= 1'b1;
                    tx_busy <= 1'b0;
                    state   <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
