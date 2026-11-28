// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * Bring-up design for the HVS PCIe-OPT01 rev.F (XC7K70T-FBG676-1)
 *
 * One bitstream that checks the board features not yet verified:
 *
 *   Faceplate LEDs (active low, known good):
 *     E15 red 1    blinks at 1 Hz from the 50 MHz oscillator (D24).
 *                  Dark or steady: the 50 MHz clock is not running.
 *     E16 green 1  blinks at 1 Hz from the 200 MHz oscillator (AA10/AB10).
 *     E17 red 2    lit while DIP switch 1 (D19) reads 1
 *     E18 green 2  lit while DIP switch 2 (C19) reads 1
 *
 *   SMD LEDs D5 D3 D6 D4 D8 D7 D10 D9: a running light, driven active high.
 *     One LED lit   -> the SMD LEDs are active high.
 *     One LED dark  -> they are active low.
 *     DIP switch 1 pauses it, DIP switch 2 reverses it.
 *
 *   UART on J7 (DTX = T19 out, DRX = U19 in), 115200 8N1:
 *     one status line per second with the switch levels and the 50 MHz
 *     clock state; received characters are echoed.
 *
 * Everything runs from the 200 MHz clock except the 50 MHz blinker and the
 * 50 MHz half of clock_alive.  The design has no reset input; a short
 * power-on reset is generated internally.
 */
module bringup_top (
    input  wire logic       clk_200mhz_p,   // AA10, LVDS
    input  wire logic       clk_200mhz_n,   // AB10
    input  wire logic       clk_50mhz,      // D24, LVCMOS33

    output logic      [3:0] led_fp_n,       // E15 E16 E17 E18, active low
    output logic      [7:0] led,            // D26 D25 C26 C21 G25 F25 E26 E25
    input  wire logic [1:0] sw,             // D19 C19

    output logic            uart_tx,        // T19, J7 DTX
    input  wire logic       uart_rx         // U19, J7 DRX
);

    localparam int CLK_HZ   = 200_000_000;
    localparam int CLK50_HZ = 50_000_000;
    localparam int BAUD     = 115_200;

    // -----------------------------------------------------------------
    // Clocks
    // -----------------------------------------------------------------
    logic clk_200mhz_ibuf;
    logic clk;          // 200 MHz system clock
    logic clk50_ibuf;   // net name used by CLOCK_DEDICATED_ROUTE in the XDC
    logic clk50;

    IBUFDS #(
        .DIFF_TERM   ("FALSE"),
        .IBUF_LOW_PWR("FALSE")
    ) clk_200mhz_ibufds_inst (
        .I (clk_200mhz_p),
        .IB(clk_200mhz_n),
        .O (clk_200mhz_ibuf)
    );

    BUFG clk_200mhz_bufg_inst (.I(clk_200mhz_ibuf), .O(clk));

    // D24 is the N side of an SRCC pair, so it cannot reach the BUFG on
    // the dedicated route (XDC: CLOCK_DEDICATED_ROUTE FALSE).
    IBUF clk50_ibuf_inst (.I(clk_50mhz), .O(clk50_ibuf));
    BUFG clk50_bufg_inst (.I(clk50_ibuf), .O(clk50));

    // -----------------------------------------------------------------
    // Power-on reset: held for 256 cycles after configuration
    // -----------------------------------------------------------------
    logic [7:0] por_count = '0;
    logic       rst       = 1'b1;

    always_ff @(posedge clk) begin : power_on_reset
        if (por_count != '1) begin
            por_count <= por_count + 1'b1;
        end else begin
            rst <= 1'b0;
        end
    end : power_on_reset

    // -----------------------------------------------------------------
    // Inputs
    // -----------------------------------------------------------------
    // uart_rx synchronises its own input; only the switches need it here
    logic [1:0] sw_s;

    sync_bits #(.N(2)) sw_sync_inst (
        .clk(clk),
        .in (sw),
        .out(sw_s)
    );

    // -----------------------------------------------------------------
    // Faceplate LEDs: clock blinkers and switch levels
    // -----------------------------------------------------------------
    logic blink_50;
    logic blink_200;

    blinker #(.HALF_PERIOD(CLK50_HZ / 2)) blink_50_inst (
        .clk(clk50),
        .out(blink_50)
    );

    blinker #(.HALF_PERIOD(CLK_HZ / 2)) blink_200_inst (
        .clk(clk),
        .out(blink_200)
    );

    // active low: drive 0 to light
    assign led_fp_n[0] = ~blink_50;
    assign led_fp_n[1] = ~blink_200;
    assign led_fp_n[2] = ~sw_s[0];
    assign led_fp_n[3] = ~sw_s[1];

    // -----------------------------------------------------------------
    // SMD LEDs: running light, 8 steps per second
    // -----------------------------------------------------------------
    led_chaser #(
        .N   (8),
        .STEP(CLK_HZ / 8)
    ) chaser_inst (
        .clk    (clk),
        .pause  (sw_s[0]),
        .reverse(sw_s[1]),
        .leds   (led)
    );

    // -----------------------------------------------------------------
    // UART: status line once per second, echo
    // -----------------------------------------------------------------
    logic       clk50_ok;
    logic       tick_1hz;
    logic       blink_200_d = 1'b0;
    logic [7:0] rx_data;
    logic       rx_valid;
    logic [7:0] tx_data;
    logic       tx_valid;
    logic       tx_ready;

    clock_alive clk50_alive_inst (
        .clk     (clk),
        .test_clk(clk50),
        .alive   (clk50_ok)
    );

    // one pulse per second: rising edge of the 200 MHz blinker
    always_ff @(posedge clk) begin : tick_gen
        blink_200_d <= blink_200;
    end : tick_gen

    assign tick_1hz = blink_200 && !blink_200_d;

    uart_rx #(.CLKS_PER_BIT(CLK_HZ / BAUD)) uart_rx_inst (
        .clk  (clk),
        .rst  (rst),
        .rxd  (uart_rx),
        .data (rx_data),
        .valid(rx_valid)
    );

    uart_hello hello_inst (
        .clk       (clk),
        .rst       (rst),
        .tick      (tick_1hz),
        .sw        (sw_s),
        .clk50_ok  (clk50_ok),
        .echo_data (rx_data),
        .echo_valid(rx_valid),
        .tx_data   (tx_data),
        .tx_valid  (tx_valid),
        .tx_ready  (tx_ready)
    );

    uart_tx #(.CLKS_PER_BIT(CLK_HZ / BAUD)) uart_tx_inst (
        .clk  (clk),
        .rst  (rst),
        .data (tx_data),
        .valid(tx_valid),
        .ready(tx_ready),
        .txd  (uart_tx)
    );

endmodule : bringup_top

`resetall
