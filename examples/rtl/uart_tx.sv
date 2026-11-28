// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * UART transmitter, 8N1
 *
 * Handshake: the byte on `data` is taken in the cycle where
 * `valid && ready`.  `ready` is high while the transmitter is idle.
 * `txd` idles high.  CLKS_PER_BIT = clock frequency / baud rate.
 */
module uart_tx #(
    parameter int CLKS_PER_BIT = 1736   // 200 MHz / 115200
) (
    input  wire logic       clk,
    input  wire logic       rst,
    input  wire logic [7:0] data,
    input  wire logic       valid,
    output logic            ready,
    output logic            txd
);

    logic [$clog2(CLKS_PER_BIT)-1:0] bit_timer;
    logic [3:0]                      bit_index;   // 0..9: start, 8 data, stop
    logic [9:0]                      shift;       // {stop, data, start}, LSB first
    logic                            busy;

    assign ready = !busy;

    always_ff @(posedge clk) begin : transmit
        if (rst) begin
            busy      <= 1'b0;
            txd       <= 1'b1;
            bit_timer <= '0;
            bit_index <= '0;
            shift     <= '1;
        end else if (!busy) begin
            if (valid) begin
                busy      <= 1'b1;
                shift     <= {1'b1, data, 1'b0};
                txd       <= 1'b0;            // start bit goes out at once
                bit_timer <= '0;
                bit_index <= '0;
            end
        end else if (bit_timer == CLKS_PER_BIT - 1) begin
            // end of the current bit
            bit_timer <= '0;
            if (bit_index == 9) begin
                busy <= 1'b0;                 // stop bit done
                txd  <= 1'b1;
            end else begin
                bit_index <= bit_index + 1'b1;
                txd       <= shift[bit_index + 1];
            end
        end else begin
            bit_timer <= bit_timer + 1'b1;
        end
    end : transmit

endmodule : uart_tx

`resetall
