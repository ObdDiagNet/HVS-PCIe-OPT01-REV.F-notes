// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * Running light ("chaser") for N LEDs
 *
 * Exactly one bit of `leds` is 1; it moves one position every STEP clock
 * cycles.  `pause` freezes it, `reverse` changes the direction.
 *
 * Used to find the LED polarity: if exactly one LED is lit the LEDs are
 * active high; if exactly one LED is dark they are active low.
 */
module led_chaser #(
    parameter int N    = 8,
    parameter int STEP = 25_000_000   // cycles per step
) (
    input  wire logic         clk,
    input  wire logic         pause,
    input  wire logic         reverse,
    output logic      [N-1:0] leds
);

    logic [$clog2(STEP)-1:0] count = '0;

    initial leds = N'(1);

    always_ff @(posedge clk) begin : step
        if (!pause) begin
            if (count == STEP - 1) begin
                count <= '0;
                // rotate the single 1 left or right
                if (reverse)
                    leds <= {leds[0], leds[N-1:1]};
                else
                    leds <= {leds[N-2:0], leds[N-1]};
            end else begin
                count <= count + 1'b1;
            end
        end
    end : step

endmodule : led_chaser

`resetall
