// =============================================================================
// Module : top  (FPGA I/O Wrapper for xc7s50 – Arty S7-50)
// Description : Wraps the RISC-V datapath with board-level I/O.
//
//   Clock   : 12 MHz oscillator on pin E3  (CLK12)
//   Reset   : Button BTN0 on pin C2        (active-low on board, inverted here)
//   LEDs    : 4x LEDs  E1, F6, G6, G4     – show PC[5:2] (instruction index)
//   RGB LED : R=F5, G=E5, B=G5            – show cpu_run (heartbeat)
//   Switches: sw[3:0] H14,H13,G13,G12     – sw[0] manual step enable
//
//   Clock divider reduces 12 MHz to ~1 Hz for human-visible LED step.
//   Set FAST_SIM parameter to 1 to skip divider in simulation.
//
// Target Device: xc7s50-csga324-1 (Spartan-7 on Arty S7-50)
// =============================================================================
`timescale 1ns/1ps

module top #(
    parameter FAST_SIM   = 0,          // 1 = no divider (simulation)
    parameter CLK_DIV    = 12_000_000  // divide 12 MHz -> 1 Hz
)(
    input        clk,       // 12 MHz board clock
    input        rst_n,     // BTN0 (active-low)
    input  [3:0] sw,        // slide switches
    output [3:0] led,       // green LEDs
    output       led_r,     // RGB red
    output       led_g,     // RGB green
    output       led_b      // RGB blue
);

    // ── Clock divider ─────────────────────────────────────────────────────────
    reg [31:0] div_cnt = 32'd0;
    reg        slow_clk = 1'b0;

    generate
        if (FAST_SIM == 0) begin : GEN_DIV
            always @(posedge clk) begin
                if (!rst_n) begin
                    div_cnt  <= 32'd0;
                    slow_clk <= 1'b0;
                end else if (div_cnt == (CLK_DIV/2 - 1)) begin
                    div_cnt  <= 32'd0;
                    slow_clk <= ~slow_clk;
                end else begin
                    div_cnt  <= div_cnt + 1'b1;
                end
            end
        end else begin : GEN_FAST
            always @(*) slow_clk = clk;
        end
    endgenerate

    // ── CPU clock gate (sw[0] = run, sw[1] = single-step mode) ───────────────
    wire cpu_clk = slow_clk;

    // ── RISC-V Processor ─────────────────────────────────────────────────────
    wire [31:0] PC_probe;   // probe PC from inside for LED display

    architecture CPU (
        .clk(cpu_clk),
        .rst(~rst_n)       // convert active-low button to active-high rst
    );

    // Tap PC through the hierarchy (Vivado allows direct net reference in same design)
    // In Vivado, connect via debug probes or mark as keep – here we use a direct assign
    assign PC_probe = CPU.PC;

    // ── LED outputs ──────────────────────────────────────────────────────────
    // Show instruction index in PC[5:2] on the 4 green LEDs
    assign led   = PC_probe[5:2];

    // Heartbeat: slow_clk blinks the green channel of the RGB LED
    assign led_r = 1'b0;
    assign led_g = slow_clk;       // heartbeat
    assign led_b = CPU.Zero;       // lights when ALU result is zero

endmodule
