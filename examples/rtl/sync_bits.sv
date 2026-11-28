// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * 2-FF synchroniser for N independent asynchronous inputs
 * (switches, UART RX).  Each bit is synchronised on its own; there is no
 * guarantee that bits changing together arrive together.
 */
module sync_bits #(
    parameter int N    = 1,
    parameter bit INIT = 1'b0
) (
    input  wire logic         clk,
    input  wire logic [N-1:0] in,
    output logic      [N-1:0] out
);

    (* ASYNC_REG = "TRUE" *) logic [N-1:0] stage0 = {N{INIT}};
    (* ASYNC_REG = "TRUE" *) logic [N-1:0] stage1 = {N{INIT}};

    always_ff @(posedge clk) begin : sync
        stage0 <= in;
        stage1 <= stage0;
    end : sync

    assign out = stage1;

endmodule : sync_bits

`resetall
