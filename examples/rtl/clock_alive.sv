// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * Clock activity detector
 *
 * Tells whether `test_clk` is running, as seen from `clk`.
 *
 * test_clk domain: a free-running counter; its bit DIV_BITS-1 toggles every
 *                  2^(DIV_BITS-1) test_clk cycles.
 * clk domain:      that bit goes through a 2-FF synchroniser.  `alive` is
 *                  set on every edge and cleared after TIMEOUT clk cycles
 *                  without an edge.
 *
 * With the defaults (test_clk 50 MHz, clk 200 MHz) the toggle period is
 * 2.56 us and the timeout 1 ms, so `alive` follows the clock within 1 ms.
 */
module clock_alive #(
    parameter int DIV_BITS = 7,         // test_clk divider: toggle every 64 cycles
    parameter int TIMEOUT  = 200_000    // clk cycles without an edge -> dead
) (
    input  wire logic clk,
    input  wire logic test_clk,
    output logic      alive
);

    // test_clk domain
    logic [DIV_BITS-1:0] div = '0;

    always_ff @(posedge test_clk) begin : divide
        div <= div + 1'b1;
    end : divide

    // clk domain
    (* ASYNC_REG = "TRUE" *) logic [1:0] sync = '0;
    logic                               last = 1'b0;
    logic [$clog2(TIMEOUT)-1:0]         idle = '0;

    initial alive = 1'b0;

    always_ff @(posedge clk) begin : detect
        sync <= {sync[0], div[DIV_BITS-1]};
        last <= sync[1];
        if (sync[1] != last) begin
            idle  <= '0;
            alive <= 1'b1;
        end else if (idle == TIMEOUT - 1) begin
            alive <= 1'b0;
        end else begin
            idle <= idle + 1'b1;
        end
    end : detect

endmodule : clock_alive

`resetall
