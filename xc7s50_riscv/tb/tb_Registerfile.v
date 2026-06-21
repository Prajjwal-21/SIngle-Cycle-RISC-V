// =============================================================================
// Testbench : tb_Registerfile
// Description : Tests read/write, x0 hardwired-zero, and simultaneous R/W.
// =============================================================================
`timescale 1ns/1ps

module tb_Registerfile;

    reg        clk = 0;
    reg        RegWrite;
    reg  [4:0] R1, R2, W1;
    reg  [31:0] WD1;
    wire [31:0] RD1, RD2;

    Registerfile #(.Width(32)) uut (
        .clk(clk), .RegWrite(RegWrite),
        .R1(R1), .R2(R2), .W1(W1), .WD1(WD1),
        .RD1(RD1), .RD2(RD2)
    );

    always #5 clk = ~clk;  // 100 MHz sim clock

    initial begin
        $dumpfile("tb_Registerfile.vcd");
        $dumpvars(0, tb_Registerfile);

        // ── Read initial values (pre-loaded) ─────────────────────────────────
        RegWrite=0; R1=5'd1; R2=5'd2; W1=5'd0; WD1=32'd0; #12;
        $display("Read x1=%0d x2=%0d (expect 1 2)", RD1, RD2);

        // ── Write x15 = 0xDEADBEEF ───────────────────────────────────────────
        W1=5'd15; WD1=32'hDEADBEEF; RegWrite=1; @(posedge clk); #1;
        RegWrite=0; R1=5'd15; R2=5'd0; #5;
        $display("Read x15=%h (expect DEADBEEF), x0=%0d (expect 0)", RD1, RD2);

        // ── x0 never changes ─────────────────────────────────────────────────
        W1=5'd0; WD1=32'hFFFFFFFF; RegWrite=1; @(posedge clk); #1;
        RegWrite=0; R1=5'd0; #5;
        $display("Read x0=%0d after write attempt (expect 0)", RD1);

        // ── Read-during-write (same reg) ─────────────────────────────────────
        W1=5'd7; WD1=32'd999; RegWrite=1; R1=5'd7; #1;
        $display("Read x7 during write=%0d", RD1); // async read, sees old value
        @(posedge clk); #1;
        RegWrite=0; #5;
        $display("Read x7 after write=%0d (expect 999)", RD1);

        $display("\n=== tb_Registerfile DONE ===");
        $finish;
    end
endmodule
