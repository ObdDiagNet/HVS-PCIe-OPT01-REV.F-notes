// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * Status line generator with echo
 *
 * On every `tick` pulse it sends one status line to the UART transmitter:
 *
 *     "OPT01 rev.F  sw1=X sw2=Y  clk50=OK\r\n"   (or "clk50=--")
 *
 * X / Y are the levels read on the DIP switch pins ('0' or '1'); clk50
 * reports whether the 50 MHz oscillator is running.  The values are
 * sampled when the line starts.
 *
 * Bytes received by the UART (`echo_data` / `echo_valid`) are sent back.
 * One echo byte is buffered; an echo byte has priority over the next
 * character of the status line, so typed characters may appear in the
 * middle of a line.  If a second byte arrives before the first was sent,
 * the first is overwritten.
 *
 * Transmitter interface: `tx_data` is taken when `tx_valid && tx_ready`.
 */
module uart_hello (
    input  wire logic       clk,
    input  wire logic       rst,
    input  wire logic       tick,        // 1-cycle pulse: start a status line
    input  wire logic [1:0] sw,          // DIP switch levels (synchronised)
    input  wire logic       clk50_ok,

    input  wire logic [7:0] echo_data,
    input  wire logic       echo_valid,

    output logic      [7:0] tx_data,
    output logic            tx_valid,
    input  wire logic       tx_ready
);

    // Message template as a packed vector: first character in the top byte.
    // MSG_LEN must match the string length.
    localparam int               MSG_LEN = 36;
    localparam logic [8*MSG_LEN-1:0] MSG = "OPT01 rev.F  sw1=0 sw2=0  clk50=--\r\n";
    // character positions that are replaced at run time
    localparam int POS_SW1   = 17;
    localparam int POS_SW2   = 23;
    localparam int POS_CLK50 = 32;   // two characters

    logic                       sending;     // status line in progress
    logic [$clog2(MSG_LEN)-1:0] index;       // next character of the line
    logic [1:0]                 sw_latched;
    logic                       clk50_latched;

    logic       echo_pending;
    logic [7:0] echo_byte;

    // Character of the status line at position `index`, with the live
    // values substituted.
    function automatic logic [7:0] msg_char(input int i, input logic [1:0] s, input logic ok);
        case (i)
            POS_SW1:       return s[0] ? "1" : "0";
            POS_SW2:       return s[1] ? "1" : "0";
            POS_CLK50:     return ok ? "O" : "-";
            POS_CLK50 + 1: return ok ? "K" : "-";
            default:       return MSG[8*(MSG_LEN-1-i) +: 8];
        endcase
    endfunction

    // The transmitter takes the byte in the cycle tx_valid && tx_ready;
    // echo bytes go first.
    always_comb begin : tx_select
        if (echo_pending) begin
            tx_valid = 1'b1;
            tx_data  = echo_byte;
        end else begin
            tx_valid = sending;
            tx_data  = msg_char(int'(index), sw_latched, clk50_latched);
        end
    end : tx_select

    always_ff @(posedge clk) begin : sequencer
        if (rst) begin
            sending       <= 1'b0;
            index         <= '0;
            sw_latched    <= '0;
            clk50_latched <= 1'b0;
            echo_pending  <= 1'b0;
            echo_byte     <= '0;
        end else begin
            // advance whichever source was just accepted
            if (tx_valid && tx_ready) begin
                if (echo_pending) begin
                    echo_pending <= 1'b0;
                end else if (index == MSG_LEN - 1) begin
                    sending <= 1'b0;
                    index   <= '0;
                end else begin
                    index <= index + 1'b1;
                end
            end

            // a newly received byte (set after the clear above, so it wins)
            if (echo_valid) begin
                echo_pending <= 1'b1;
                echo_byte    <= echo_data;
            end

            // start a new line; a tick during a line is ignored
            if (tick && !sending) begin
                sending       <= 1'b1;
                index         <= '0;
                sw_latched    <= sw;
                clk50_latched <= clk50_ok;
            end
        end
    end : sequencer

endmodule : uart_hello

`resetall
