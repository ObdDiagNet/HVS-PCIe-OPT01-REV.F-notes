// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * UART receiver, 8N1
 *
 * `rxd` is synchronised internally.  A falling edge starts a frame; each
 * bit is sampled in its middle.  `valid` pulses for one cycle with the
 * received byte on `data`.  Frames with a bad stop bit are dropped.
 */
module uart_rx #(
    parameter int CLKS_PER_BIT = 1736   // 200 MHz / 115200
) (
    input  wire logic       clk,
    input  wire logic       rst,
    input  wire logic       rxd,
    output logic [7:0]      data,
    output logic            valid
);

    typedef enum logic [1:0] {
        IDLE,   // waiting for the start bit edge
        START,  // half a bit in: check the start bit is still low
        DATA,   // sampling 8 data bits
        STOP    // sampling the stop bit
    } state_t;

    logic [2:0] rxd_sync = '1;   // 2-FF synchroniser plus one stage for edge detect
    logic       rxd_s;

    state_t                          state;
    logic [$clog2(CLKS_PER_BIT)-1:0] bit_timer;
    logic [2:0]                      bit_index;
    logic [7:0]                      shift;

    always_ff @(posedge clk) begin : sync
        rxd_sync <= {rxd_sync[1:0], rxd};
    end : sync

    assign rxd_s = rxd_sync[1];

    always_ff @(posedge clk) begin : receive
        valid <= 1'b0;
        if (rst) begin
            state     <= IDLE;
            bit_timer <= '0;
            bit_index <= '0;
            shift     <= '0;
            data      <= '0;
        end else begin
            case (state)
                IDLE: begin
                    if (rxd_sync[2] && !rxd_s) begin   // falling edge
                        state     <= START;
                        bit_timer <= '0;
                    end
                end

                START: begin
                    if (bit_timer == CLKS_PER_BIT / 2 - 1) begin
                        bit_timer <= '0;
                        bit_index <= '0;
                        // glitch shorter than half a bit: back to idle
                        state     <= rxd_s ? IDLE : DATA;
                    end else begin
                        bit_timer <= bit_timer + 1'b1;
                    end
                end

                DATA: begin
                    if (bit_timer == CLKS_PER_BIT - 1) begin
                        bit_timer <= '0;
                        shift     <= {rxd_s, shift[7:1]};   // LSB first
                        if (bit_index == 7)
                            state <= STOP;
                        bit_index <= bit_index + 1'b1;
                    end else begin
                        bit_timer <= bit_timer + 1'b1;
                    end
                end

                STOP: begin
                    if (bit_timer == CLKS_PER_BIT - 1) begin
                        bit_timer <= '0;
                        state     <= IDLE;
                        if (rxd_s) begin
                            data  <= shift;
                            valid <= 1'b1;
                        end
                    end else begin
                        bit_timer <= bit_timer + 1'b1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end : receive

endmodule : uart_rx

`resetall
